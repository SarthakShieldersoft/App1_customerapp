//
//  FileView.swift
//  Stashfin
//
//  Created by Mac Mini on 15/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import MobileCoreServices


protocol FileViewDelegate {
    func updateDocID(docID: String)
}

class FileView: UIView {
    
    private var delegate: FileViewDelegate?
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var cardView: UIView!
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var iconImageView: UIImageView!
    
    private(set) var isDocUploaded = false
    private var parentVC: BankStatementVC_New!

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("FileView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(delegate: FileViewDelegate? = nil, parentVC: BankStatementVC_New) {
        
        self.delegate = delegate
        self.parentVC = parentVC
        
        iconImageView.image = UIImage(named: "upload_pdf")
        
        titleLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        titleLabel.text = "Upload Bank Statement"
    }
    
    @IBAction func uploadBGButtonClicked(_ sender: Any)
    {
        if self.parentVC.isBankSelected()
        {
            let documentPickerController = UIDocumentPickerViewController(documentTypes: [String(kUTTypePDF)], in: .import)
            documentPickerController.delegate = self
            documentPickerController.allowsMultipleSelection = false
            self.parentVC.present(documentPickerController, animated: true)
        }
    }
    
    private func uploadDocumentOnServer(documentURL: URL? = nil, fileName: String) {
        var docString = ""

        if let url = documentURL {
            do {
                let data = try Data(contentsOf: url)
                docString = data.base64()
            }
            catch {}
        }
        
        if !docString.isEmpty {
            
            let param: [String: Any] = ["mode"      : "uploadBankStatementFile",
                                        "bankStmt"  : docString]
            
            Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
                
                if let dictionary = responseObj as? [String : Any], let docID = dictionary["doc_id"] {
                    self.delegate?.updateDocID(docID: "\(docID)")
                    self.titleLabel.text = fileName
                    self.iconImageView.image = UIImage(named: "select")
                    self.isDocUploaded = true
                }
                
            }, failure: { (error, responseObj) in
                
                if let error = error {
                    CommonAlert.shared().showAlert(message: error)
                }
                
            }, noNetwork: { (noNetwork) in
                
            })
        }
    }
}

extension FileView: UIDocumentPickerDelegate {
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        self.uploadDocumentOnServer(documentURL: urls[0], fileName: urls[0].lastPathComponent)
    }
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        parentVC.dismiss(animated: true, completion: nil)
    }
}
