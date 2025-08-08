//
//  QRScannerViewController.swift
//  QRCodeReader
//
//  Created by KM, Abhilash a on 08/03/19.
//  Copyright © 2019 KM, Abhilash. All rights reserved.
//

import UIKit

class QRScannerViewController: UIViewController {
    
    @IBOutlet weak var scannerView: QRScannerView! {
        didSet {
            scannerView.delegate = self
        }
    }
    @IBOutlet weak var scanButton: NextButtonView!
    @IBOutlet weak var skipButton: UIButton!
    @IBOutlet weak var staticLbl: UILabel!
    
    var barcodeDataArr: [BarcodeData]? {
        didSet {
            if barcodeDataArr != nil , barcodeDataArr?.count != 0 {
                self.pushViewController()
            }else{
                // to do 
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "Basic Details", showRightMenu: true, showReferIcon: true)
        }
        
        if !scannerView.isRunning {
            scannerView.startScanning()
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if !scannerView.isRunning {
            scannerView.stopScanning()
        }
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func makeAttributedString(firstString : String , secondString : String) -> NSMutableAttributedString {
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: firstString, attributes: [.font: CustomFont.shared().GETFONT_BOLD(20)]))
        fullAttributedString.append(NSAttributedString(string: secondString, attributes:[.font: CustomFont.shared().GETFONT_REGULAR(16)]))
        return fullAttributedString
    }
    
    func doInitialConfigurations(){
        scanButton.setProperties(nextBtnTitle: "Scan", delegate: self, tag: 999, isEnabled: true)
        staticLbl.attributedText = makeAttributedString(firstString: "Aadhaar Scan!\n\n", secondString: "Scan your Aadhaar Card QR code for \n faster approval")
        scannerView.isHidden = true
        skipButton.titleLabel?.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        skipButton.titleLabel?.text = "Skip"
        
    }
    
    @IBAction func SkipButtonAction(_ sender: UIButton) {
        pushViewController()
    }
}


extension QRScannerViewController: QRScannerViewDelegate {
    func qrScanningDidStop() {
        
    }
    
    func qrScanningDidFail() {
        CommonAlert.shared().showAlert(message: "Scanning Failed. Please try again")
    }
    
    func qrScanningSucceededWithCode(_ str: String?) {
        let parser = MyParser(xml: CommonUtils.shared().getValidatedString(string: str))
        let barcodes = parser.parseXML() // array of barcodes
        barcodeDataArr = barcodes
    }
}


extension QRScannerViewController {
    func  pushViewController(){
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "BasicAddressDetailVC", storyboardName: Storyboard.USERJ1) as? BasicAddressDetailVC
        vc?.barcodeData = barcodeDataArr?.first
        self.navigationController?.pushViewController(vc!, animated: true)
    }
}

extension QRScannerViewController:NextButtonDelegate{
    func nextButtonAction(tag: Int) {
        if tag == 999 {
            scannerView.isHidden = false
            scannerView.doInitialSetup()
            scannerView.startScanning()
        }
    }
}


