//
//  ApplicationStatusVC.swift
//  Stashfin
//
//  Created by Mac Mini on 04/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import MobileCoreServices


class ApplicationStatusVC: UIViewController {
    
    @IBOutlet weak var bgViewHeightConstant: NSLayoutConstraint!
    @IBOutlet weak var statusViewHeight: NSLayoutConstraint!
    @IBOutlet weak var statusView: UIView!

    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var cardView: CustomCardView!
    @IBOutlet weak var submittedImageView: UIImageView!
    @IBOutlet weak var approvedImageView: UIImageView!
    @IBOutlet weak var doneImageView: UIImageView!

    @IBOutlet weak var static1Label: UILabel!
    @IBOutlet weak var static2Label: UILabel!
    
    @IBOutlet weak var uploadButton: UIButton!
    @IBOutlet weak var buttonView: NextButtonView!

    private var galleryDocumentPopupView: UploadOptionView!
    private var pManager: PhotoManager?

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        #if SENTINEL
        bgView.isHidden = true
        statusView.isHidden = false
        bgViewHeightConstant.constant = 0
        #elseif STASHFIN
        bgView.isHidden = false
        statusView.isHidden = true
        statusViewHeight.constant = 0
        #endif
        
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.APPLICATION_STATUS.rawValue
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "  Application Status", showRightMenu: true, showReferIcon: true, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
                
        setRespectiveCardView()
        
        static1Label.text = "Credit Facility Application Form"
        static1Label.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        
        static2Label.text = "Upload your signed Credit Facility Application Form in PDF format"
        static2Label.font = CustomFont.shared().GETFONT_REGULAR(16)
        
        uploadButton.setTitle("Upload", for: .normal)
        uploadButton.setRoundButtonProperties()
        uploadButton.setCornerRadius()
        
        buttonView.setProperties(nextBtnTitle: "Continue", delegate: self)
    }
    
    private func setRespectiveCardView() {
        let name = "User Name".uppercased()
        let number = "0000000000000000"
        let expiry = "00/0000"
        
        #if SENTINEL
        cardView.setProperties(name: "", cardNumber: "", expiry: "", cvv: "", cardType: .Army, showCardBanner: false)
        #elseif STASHFIN
        cardView.setProperties(name: name, cardNumber: number, expiry: expiry, cvv: "", cardType: .Dummy, showCardBanner: false)
        #endif
        
//        let bundleID = Bundle.main.bundleIdentifier
//        if bundleID == "com.Stashfin.Sentinal"{
//            cardView.setProperties(name: "", cardNumber: "", expiry: "", cvv: "", cardType: .Army, showCardBanner: false)
//        }else{
//            cardView.setProperties(name: name, cardNumber: number, expiry: expiry, cvv: "", cardType: .Dummy, showCardBanner: false)
//        }
    }
        
    @IBAction func uploadButtonAction(_ sender: Any) {
        
       if self.galleryDocumentPopupView == nil {
            self.galleryDocumentPopupView = .fromNib()
            self.galleryDocumentPopupView?.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self)
            self.view.addSubview(self.galleryDocumentPopupView)
        }
        self.galleryDocumentPopupView?.setIndex(index: 0)
        self.galleryDocumentPopupView.alpha = 1
    }
    
    private func uploadDocumentOnServer(image: UIImage? = nil, documentURL: URL? = nil) {
        var docString = ""
        var captureSource = ""
        
        if let image = image {
            //image from camera/gallery
            captureSource = "gallery"
            
            if let base64 = image.base64() {
                docString = base64
            }
        }
        else {
            //local pdf document
            captureSource = "doc"

            if let url = documentURL {
                do {
                    let data = try Data(contentsOf: url)
                    docString = data.base64()
                }
                catch {}
            }
        }
        
        if !docString.isEmpty {
            
            let param: [String: Any] = ["mode"                      : "document_upload",
                                        "document_field"            : "other",
                                        "document_name"             : "Credit Application Form",
                                        "document_string"           : docString,
                                        "document_capture_source"   : captureSource]
            
            Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
                
                if let dictionary = responseObj as? [String : Any] {
                    if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                        self.static2Label.text = "You have successfully uploaded your signed Credit Facility Application Form. In case you have uploaded a blurred image or would like to re-upload the form again, please click on 'Upload'"
                    }
                    else {
                        CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                    }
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

extension ApplicationStatusVC: UploadOptionDelegate {
    
    func openGallery(index: Int) {
        self.pManager = PhotoManager()
        self.pManager?.delegate = self
        self.pManager?.checkPhotoLibraryPermission(vc: self)
    }
    
    func openDocumentDirectory(index: Int) {
        let documentPickerController = UIDocumentPickerViewController(documentTypes: [String(kUTTypePDF)], in: .import)
        documentPickerController.delegate = self
        documentPickerController.allowsMultipleSelection = false
        self.present(documentPickerController, animated: true)
    }
}

extension ApplicationStatusVC: PhotoManagerDelegate {
    func didFinishPickingImage(image: UIImage) {
        self.uploadDocumentOnServer(image: image)
    }
}

extension ApplicationStatusVC: UIDocumentPickerDelegate {
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        self.uploadDocumentOnServer(documentURL: urls[0])
    }
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        self.dismiss(animated: true, completion: nil)
    }
}

extension ApplicationStatusVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        let param: [String: Any] = ["mode" : "submiteApplicationStatus"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? Bool, status == true, let page = dictionary["landing_page"] as? String {
                    #if SENTINEL
                    Webservices.shared().fetchLoginData { isSuccess in
                        guard let landingPage =  StoredData.shared().loginDataModel?.landing_page else{
                            return
                        }
                        CommonHandler.shared().navigateToScreen(id: landingPage)                        }
                    #elseif STASHFIN
                    CommonHandler.shared().navigateToScreen(id: page, response: dictionary)
                    #endif
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}
