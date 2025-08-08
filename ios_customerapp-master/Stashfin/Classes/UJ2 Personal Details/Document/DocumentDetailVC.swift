//
//  DocumentDetailVC.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import AVFoundation
import MobileCoreServices


class DocumentUploadModel {
    var documentField, documentTitleName, documentName, documentId, documentImg, placeholderImg : String
    var reUpload : Bool
    var isRequired : Bool
    
    init(documentField: String, documentTitleName: String, documentName: String = "", documentId: String = "", documentImg: String = "", placeholderImg: String = "other_document", isRequired: Bool = false) {
        self.documentField      = documentField
        self.documentTitleName  = documentTitleName
        self.documentName       = documentName //Field only to handle where documentField = other and ovd_id Front value - Autofill Value Received from server
        self.documentId         = documentId
        self.placeholderImg     = placeholderImg
        self.reUpload           = documentImg.isEmpty || (documentField == UploadDocumentID.PROFILE_PIC) //SA-2376
        self.documentImg        = documentImg
        self.isRequired         = isRequired
    }
}


class DocumentDetailVC: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var aggrementButton: UIButton!
    
    private var documentsArray = [DocumentUploadModel]()
    private var docNamePopupView: DocNamePopupView!
    private var galleryDocumentPopupView: UploadOptionView!
    private var pManager: PhotoManager?
    private var uploadIndex: Int?
    private var otherDocsArray = [DocumentModelClasses.UploadedDocModel.OtherSelectedDocs]()
    private var isDocUpdated = false
    private var selectedProvider: DropDown?
    private var providerNumber: String?
    private var landingPage = ""
    private var restrictLivelinessTasks: Bool?

    private struct ContentModel {
        let msg: String
        let title: String
        let imageName: String
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
        getUploadedDocuments()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        if let header = CommonHandler.shared().journeyHeaderView {
            //When user comes from User Journey
            header.setTitleWith(line1: "", showRightMenu: true, isTransparentHeader: true)
        }
        else if let header = CommonHandler.shared().headerHomeView {
            //When user comes from Profile
            header.setTitleWith(line1: "Documents Upload", showBack: true, showMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
        else if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
            
            if isDocUpdated == true, let vc = CommonUtils.shared().getSpecificVC(targetClass: ProfileVC.self, navController: CommonHandler.shared().homeNavController) as? ProfileVC {
                vc.getProfileDetails()
            }
        }
    }
    
    private func setupView() {
        tableView.register(UINib(nibName: "UploadDocTVCell", bundle: nil), forCellReuseIdentifier: "UploadDocTVCell")
        tableView.tableFooterView = UIView()
        buttonView.setProperties(nextBtnTitle: "Continue", delegate: self)
        aggrementButton.setTitle("End User License Agreement", for: .normal)
        aggrementButton.setUnderline()
        
        CommonHandler.shared().addDraggableHelpButtonWith(pageName: .upload_document)

        CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "libr8_6_view_kyc_doc")
    }
    
    @IBAction private func aggrementButtonAction(){
        let link = "https://stashfin.com/licence_agreement"
        let vc = WebPageVC()
        vc.setData(url: link, urlType: .WEB_LINK)
        CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
    }
    
    private func showDocUploadAlert() {
        
        CommonAlert.shared().showAlert(title: "Document Upload!", message: "\nAll * documents are mandatory. Please upload all documents to get faster approval", okTitle: "Upload Now", cancelTitle: "Close App", okAction: { action in
            
        }, cancelAction: { action in
            
            exit(-1)
        })
    }
    
    private func getUploadedDocuments() {
        var param: [String: Any] = ["mode" : "uploaded_document_list"]
        
        if let productID = StoredData.shared().productID {
            param["product_id"] = productID
        }
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: DocumentModelClasses.UploadedDocModel.self) { data in
                    self.setDocumentData(model: data)
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func setDocumentData(model: DocumentModelClasses.UploadedDocModel)
    {
        restrictLivelinessTasks = model.restrict_liveliness_tasks
        
        if let page = model.landing_page {
            landingPage = page
        }
        
        if let otherDocs = model.other_selected_docs {
            self.otherDocsArray = otherDocs
        }
        
        if landingPage == LandingPage.DOCUMENTS_SALARY || landingPage == LandingPage.DOCUMENTS_BUSINESS {
            CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.DOCUMENT_UPLOAD.rawValue
            addKYCDocuments(model: model)
        }
        else if landingPage == LandingPage.PROFILE_PICTURE_UPLOAD {
            CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.PROFILE_SEFIE.rawValue
            addSelfieUpload(model: model)
        }
        else if landingPage == LandingPage.DOCUMENTS_ADDRESS_PROOF {
            addCurrentAddressProofDocumentForCurrentAddress()
        }
        else if landingPage == LandingPage.ARMY_DOC {
            addKYCDocuments(model: model)
            addArmyDocs(model: model)
            addAllOtherDocs(model: model)
        }
        else if landingPage == LandingPage.DOCUMENTS_PL {
            CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.DOCUMENT_UPLOAD.rawValue
            addKYCDocuments(model: model)
            addCurrentAddressProofDocuments(model: model)
        }
        else if landingPage == LandingPage.DOCUMENTS_ELV8 {
            addKYCDocuments(model: model)
            addBankingDocuments(model: model)
            addAllOtherDocs(model: model)
        }
        else {
            addKYCDocuments(model: model)
            addCurrentAddressProofDocumentForCurrentAddress()
            addAllOtherDocs(model: model)
        }
        self.tableView.reloadData()
    }
    
    private func addSelfieUpload(model: DocumentModelClasses.UploadedDocModel) {
        documentsArray.append(DocumentUploadModel(documentField: UploadDocumentID.PROFILE_PIC,
                                                  documentTitleName: "Selfie",
                                                  documentImg: CommonUtils.shared().getValidatedString(string: model.docs?.profile_pic),
                                                  placeholderImg: "user_doc",
                                                  isRequired: true))
    }
    
    private func addKYCDocuments(model: DocumentModelClasses.UploadedDocModel) {
        
        addSelfieUpload(model: model)
        
        if let pan_proof =  model.docs?.pan_proof, pan_proof.isEmpty {
            documentsArray.append(DocumentUploadModel(documentField: UploadDocumentID.PAN_PROOF,
                                                      documentTitleName: "PAN Card",
                                                      documentImg: CommonUtils.shared().getValidatedString(string: model.docs?.pan_proof),
                                                      placeholderImg: "pan_card_dialog_icon",
                                                      isRequired: true))
        }
        
        if CommonUtils.shared().getValidatedString(string: model.ovd_number).isEmpty {
            
            documentsArray.append(DocumentUploadModel(documentField: UploadDocumentID.ID_PROOF,
                                                      documentTitleName: UploadDocumentsTitle.AADHAAR_NUMBER,
                                                      isRequired: true))
        }
        
        //SA-3705
        /*
        if let id_proof = model.docs?.id_proof, id_proof.isEmpty {
            
            documentsArray.append(DocumentUploadModel(documentField: UploadDocumentID.ID_PROOF,
                                                      documentTitleName: getOvdDocName(id: model.ovd_id, appendString: "Front"),
                                                      documentName: CommonUtils.shared().getValidatedString(string: model.ovd_number),
                                                      documentImg: CommonUtils.shared().getValidatedString(string: model.docs?.id_proof),
                                                      placeholderImg: getOvdPlaceholderImage(id: model.ovd_id)+"front",
                                                      isRequired: true))
        }
        
        if let address_proof = model.docs?.address_proof, address_proof.isEmpty {
            documentsArray.append(DocumentUploadModel(documentField: UploadDocumentID.ADDRESS_PROOF,
                                                      documentTitleName: getOvdDocName(id: model.ovd_id, appendString: "Back"),
                                                      documentImg: CommonUtils.shared().getValidatedString(string: model.docs?.address_proof),
                                                      placeholderImg: getOvdPlaceholderImage(id: model.ovd_id)+"back",
                                                      isRequired: true))
        }
        */
    }
    
    private func addBankingDocuments(model: DocumentModelClasses.UploadedDocModel) {
        if let banking_proof =  model.show_banking_proof, banking_proof == 1 {
            documentsArray.append(self.getOtherDocumentModel(docName: UploadDocumentsTitle.BANKING_PROOF, placeholderImage: "bank_doc_thumbnail", isRequired: true))
        }
    }
    
    private func addArmyDocs(model: DocumentModelClasses.UploadedDocModel) {
        if model.salary_slip == true {
            if let doc = model.docs?.salary_slip1, doc.isEmpty {
                documentsArray.append(DocumentUploadModel(documentField: UploadDocumentID.SAL_SLIP1,
                                                          documentTitleName: "Salary Slip",
                                                          documentImg: CommonUtils.shared().getValidatedString(string: model.docs?.salary_slip1),
                                                          placeholderImg: "salary_slip_doc",
                                                          isRequired: true))
            }
        }
                
        if model.canteen_card == true {
            documentsArray.append((self.getOtherDocumentModel(docName: UploadDocumentsTitle.CANTEEN_CARD, placeholderImage: "other_document", isRequired: false)))
        }
    }
    
    private func addCurrentAddressProofDocumentForCurrentAddress() {
        documentsArray.append((self.getOtherDocumentModel(docName: UploadDocumentsTitle.CURR_ADD_PROOF_1, placeholderImage: "address_doc_1", isRequired: true)))
    }
    
    private func addCurrentAddressProofDocuments(model: DocumentModelClasses.UploadedDocModel) {
        if let address_proof_document_types =  model.address_proof_required, address_proof_document_types == 1 {
            documentsArray.append((self.getOtherDocumentModel(docName: UploadDocumentsTitle.CURR_ADD_PROOF_1, placeholderImage: "address_doc_1", isRequired: true)))
            
            documentsArray.append((self.getOtherDocumentModel(docName: UploadDocumentsTitle.CURR_ADD_PROOF_2, placeholderImage: "address_doc_1", isRequired: false)))
        }
    }
    
    private func addAllOtherDocs(model: DocumentModelClasses.UploadedDocModel) {
        
        //User added documents - Add rest of the otherDocsArray in documentsArray
        for doc in self.otherDocsArray {
            documentsArray.append(DocumentUploadModel(documentField: UploadDocumentID.OTHER,
                                                      documentTitleName: CommonUtils.shared().getValidatedString(string: doc.document_name),
                                                      documentId: CommonUtils.shared().getValidatedString(string: doc.id),
                                                      documentImg: CommonUtils.shared().getValidatedString(string: doc.document_path),
                                                      placeholderImg: "other_document"))
        }
    }
    
    private func getOtherDocumentModel(docName: String, placeholderImage: String, isRequired: Bool) -> DocumentUploadModel {
        
        var tempDoc: DocumentModelClasses.UploadedDocModel.OtherSelectedDocs?
        
        if let index = self.otherDocsArray.firstIndex(where: {$0.document_name?.contains(docName) ?? false}) {
            tempDoc = self.otherDocsArray[index]
            
            //Remove document from otherDocsArray as they are already being added in documentsArray
            self.otherDocsArray.remove(at: index)
        }
        
        //Default Stashfin Documents
        return DocumentUploadModel(documentField: UploadDocumentID.OTHER,
                                   documentTitleName: docName,
                                   documentName: CommonUtils.shared().getValidatedString(string: tempDoc?.document_name),
                                   documentId: CommonUtils.shared().getValidatedString(string: tempDoc?.id),
                                   documentImg: CommonUtils.shared().getValidatedString(string: tempDoc?.document_path),
                                   placeholderImg: placeholderImage,
                                   isRequired: isRequired)
    }
    
    private func getOvdDocName(id: String?, appendString: String) -> String {
        
        var ovdName = ""
        switch id {
        case "1":
            ovdName = "Aadhaar Card"
            break
        case "2":
            ovdName = "Driving Licence"
            break
        case "3":
            ovdName = "Passport"
            break
        case "4":
            ovdName = "Voter Card"
            break
        default:
            ovdName = "Aadhaar Card"
            break
        }
        return "\(ovdName) \(appendString)"
    }
    
    private func getOvdPlaceholderImage(id: String?) -> String {
        
        switch id {
        case "1":
            return "aadhaar_"
        case "2":
            return "ovd_dl_"
        case "3":
            return "ovd_passport_"
        case "4":
            return "ovd_voter_"
        default:
            return "aadhaar_"
        }
    }
    
    private func uploadDocumentOnServer(image: UIImage? = nil, documentURL: URL? = nil) {
        var docString = ""
        var captureSource = ""
        
        if let image = image {
            //image from camera/gallery
            captureSource = "camera"
            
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
        
        if !docString.isEmpty, let index = self.uploadIndex {
            let docModel = documentsArray[index]
            var docName = docModel.documentTitleName
            
            var param: [String: Any] = ["mode"                      : "document_upload",
                                        "document_field"            : docModel.documentField,
                                        "document_string"           : docString,
                                        "document_capture_source"   : captureSource]
            
            if docModel.documentField == UploadDocumentID.ID_PROOF
            {
                if docModel.documentTitleName == UploadDocumentsTitle.AADHAAR_CARD_FRONT {
                    guard let cell: UploadDocTVCell = self.tableView.cellForRow(at: IndexPath(row: index, section: 0)) as? UploadDocTVCell else {
                        return
                    }
                    param["ovd_id"] = "1"
                    param["ovd_number"] = cell.textFieldView.getFieldValue()
                }
            }
            
            if docModel.documentField == UploadDocumentID.OTHER
            {
                if docModel.documentTitleName == UploadDocumentsTitle.CURR_ADD_PROOF_1 || docModel.documentTitleName == UploadDocumentsTitle.CURR_ADD_PROOF_2 || docModel.documentTitleName == UploadDocumentsTitle.PERMANENT_ADD || docModel.documentTitleName == UploadDocumentsTitle.UTILITY_BILL || docModel.documentTitleName == UploadDocumentsTitle.BANKING_PROOF
                {
                    guard let cell: UploadDocTVCell = self.tableView.cellForRow(at: IndexPath(row: index, section: 0)) as? UploadDocTVCell else {
                        return
                    }
                    
                    if let doc = cell.getSelectedDoc() {
                        docName = "\(doc.name!) - \(docModel.documentTitleName)"
                        
                        if docModel.documentTitleName == UploadDocumentsTitle.UTILITY_BILL {
                            param["document_number"] = CommonUtils.shared().getValidatedString(string: self.providerNumber ?? "")
                            param["provider_type"] = doc.id
                            param["provider_code"] = CommonUtils.shared().getValidatedString(string: self.selectedProvider?.code ?? "")
                        }
                    }
                }
                
                if !docModel.documentId.isEmpty {
                    param["other_doc_id"] = docModel.documentId
                }
            }
            
            param["document_name"] = docName
            
            Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, requestTimeOut: 90.0, success: { (header, responseObj) in
                
                if let dictionary = responseObj as? [String : Any] {
                    if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                        if let url = dictionary["thumb_url"] as? String {
                            docModel.documentImg = url
                            docModel.reUpload = true
                            
                            if docModel.documentField == UploadDocumentID.ID_PROOF, docModel.documentTitleName == UploadDocumentsTitle.AADHAAR_CARD_FRONT {
                                if let ovdNumber = param["ovd_number"] as? String {
                                    docModel.documentName = ovdNumber
                                    
                                    //SA-2169
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                        DispatchQueue.main.async {
                                            Webservices.shared().updateAadharPANInfo(aadharNumber: ovdNumber)
                                        }
                                    }
                                }
                            }
                            else {
                                docModel.documentName = docName
                            }
                            
                            docModel.documentId = CommonUtils.shared().getValidatedString(string: dictionary["otherDocId"])
                            self.documentsArray[index] = docModel
                            self.tableView.reloadRows(at: [IndexPath(row: index, section: 0)], with: .automatic)
                            self.isDocUpdated = true
                        }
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

/*
 URL = https://devapi.stashfin.com/v2/api/

 Request Header = ["Content-Type": "application/x-www-form-urlencoded", "Accept": "application/json", "device_id": "33537313735675248", "version": "v2", "device_version": "216", "auth_token": "e5af0d43e8dcc312420fc62aa18e23bed8d464a12903ce92a87aeee293a7a877"]

 Request =======>>>> document_string=data%3Aimage%2Fjpeg%3Bbase64%2C%2F9j%2F4AVz5lKCw5rSRFPUUNEg5ApAZZkKnpUiyHFXTGhByKjESA8UARrIR0NTJK1OESVL5aYBxSAFnNSickVFtApAecUgLKzHsak%2B0HvVfAp2AaAP%2F9k%3D&document_name=Aadhaar%20Card%20Front&document_capture_source=camera&ovd_number=209470519541&ovd_id=1&document_field=id_proof&mode=document_upload&checksum=26316845cb5fe7f7aafc3fd833c8f51adde0fd6900f4193d701e62980dbc0bf9

 Response =======>>>> {"status":"success","thumb_url":"https:\/\/stashfin-storage-dev.s3.ap-south-1.amazonaws.com\/webroot\/document\/id_proof\/58903150\/aadhaar-card-front2022-09-12-17-37-24-8196.jpeg?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=AKIAU2R6AAK3CVTEMRQX%2F20220912%2Fap-south-1%2Fs3%2Faws4_request&X-Amz-Date=20220912T120724Z&X-Amz-SignedHeaders=Host&X-Amz-Expires=3600&X-Amz-Signature=fc0c30ca047d29c3db3fe341a4f1dba134112d357f2ea0a717ab4bb6d6af9f3b","message":"Your document has been uploaded successfully.","customer_id":"58903150","landing_page":"congratulations","stasheasy_site":"https:\/\/dev.stashfin.com\/","redirect_url":"https:\/\/dev.stashfin.com\/","is_pl":0,"product_code":null,"approved_loc_limit":30000,"max_loc_limit":300000,"product_data":[{"product_id":1,"amount":300000,"tenure":36,"emi_amount":"11770","action_title":"Check Eligibility","journey_switch":null}],"http_code":200}
 */

extension DocumentDetailVC : UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return documentsArray.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "UploadDocTVCell", for: indexPath) as! UploadDocTVCell
        
        if landingPage == LandingPage.DOCUMENTS_SALARY || landingPage == LandingPage.DOCUMENTS_BUSINESS {
            cell.setProperties(delegate: self, dataObj: documentsArray[indexPath.row], showKYCDescription: (indexPath.row == 0), showAddressDescription: false, showAddDocButton: false, index: indexPath.row+1)
        }
        else if landingPage == LandingPage.DOCUMENTS_PL{
            cell.setProperties(delegate: self, dataObj: documentsArray[indexPath.row], showKYCDescription: (indexPath.row == 0), showAddressDescription: (indexPath.row == (documentsArray.count - 1)), showAddDocButton: false, index: indexPath.row+1)
            
        }
        else {
            cell.setProperties(delegate: self, dataObj: documentsArray[indexPath.row], showKYCDescription: (indexPath.row == 0), showAddressDescription: (indexPath.row == (documentsArray.count - 1)), showAddDocButton: (indexPath.row == (documentsArray.count - 1)), index: indexPath.row+1)
        }
        
        return cell
    }
}

extension DocumentDetailVC: UploadDocDelegate {
    
    func addNewDocButtonAction() {
        if self.docNamePopupView == nil {
            self.docNamePopupView = .fromNib()
            self.docNamePopupView?.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self)
            self.view.addSubview(self.docNamePopupView)
        }
        self.docNamePopupView.showPopup()
    }
    
    func showCameraOption(index: Int) {
        
        self.uploadIndex = index - 1
        let docModel = documentsArray[self.uploadIndex!]
        if (docModel.documentField == UploadDocumentID.PROFILE_PIC){
            if #available(iOS 12.5,*){
                checkCameraPermission()
            }else{
                showAlert()
            }
            
        }else{
            self.pManager = PhotoManager()
            self.pManager?.delegate = self
            self.pManager?.isCircularCropping = docModel.documentField == UploadDocumentID.PROFILE_PIC
            self.pManager?.showOverlay = docModel.documentField == UploadDocumentID.PAN_PROOF
            self.pManager?.imageUsingCameraWith(vc: self)
        }
    }
    
    
    func showAlert(){
        
        CommonAlert.shared().showAlert(title: "Upgrade Required", message: "Feature not available on this version of iOS. Please upgrade to the latest version of iOS to proceed", okTitle: "Ok")
    }
    
    func checkCameraPermission() {
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else { return }
        
        do {
            _ = try AVCaptureDeviceInput(device: videoCaptureDevice)
            pushPreviewScreen()
        }
        catch _ {
            CommonAlert.shared().showCameraPermissionAlert()
        }
    }
    
    func pushPreviewScreen(){
        let storyBoard : UIStoryboard = UIStoryboard(name: Storyboard.USERJ2, bundle:nil)
        let vc = storyBoard.instantiateViewController(withIdentifier: "PreviewScreenViewController") as! PreviewScreenViewController
        vc.setData(restrictLivelinessTasks: self.restrictLivelinessTasks)
        vc.delegate = self
        CommonHandler.shared().loginNavController.pushViewController(vc , animated: true)
    }
    
    func showGalleryDocumentOptions(index: Int) {
        if self.galleryDocumentPopupView == nil {
            self.galleryDocumentPopupView = .fromNib()
            self.galleryDocumentPopupView?.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self)
            self.view.addSubview(self.galleryDocumentPopupView)
        }
        self.galleryDocumentPopupView?.setIndex(index: index)
        self.galleryDocumentPopupView.alpha = 1
    }
    
    func showProviderPopupView(array: [DropDown]?, title: String, tfPlaceholder: String, fromCamera: Bool, cellIndex: Int) {
        let providerPopupView: ProviderPopupView = .fromNib()
        
        providerPopupView.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self, list: array, title: title, tfPlaceholder: tfPlaceholder, fromCamera: fromCamera, cellIndex: cellIndex)
        
        self.view.addSubview(providerPopupView)
        providerPopupView.showPopup()
    }
    
    func showBankingPopupView(id: String, fromCamera: Bool, cellIndex: Int) {
        let contentModel = getContent(id: id)

        let textPopupView: CustomPopupView = .fromNib()
        textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        textPopupView.setProperties(title: contentModel.title, message: contentModel.msg, delegate: self, showCloseButton: true, showHeaderImage: true, headerImage: contentModel.imageName, showNextButton: true, nextButtonTitle: "Capture")
        textPopupView.setProperties(fromCamera: fromCamera, cellIndex: cellIndex)
        self.view.addSubview(textPopupView)
        textPopupView.showPopup()
    }
    
    private func getContent(id: String) -> ContentModel {
        if id == "1" {
            //Passbook
            let msg = "<html><body><center><p>Use your phone camera to click a photo of the first page of your Bank Passbook.<br>Please make sure all the below details are mentioned on your Bank Passbook:<br><br>IFSC Code | Account Number | Full Name<br><br>The photo should be clear. Blurred and unreadable photo may be rejected</p></center></body></html>"
                    
            return ContentModel(msg: msg, title: "Passbook", imageName: "passbook")
        }
        else if id == "2" {
            //Cheque
            let msg = "<html><body><center><p>Use your phone camera to click a photo of the front and back sides of your Bank Cheque.<br>Please make sure all the below details are mentioned on your Bank Cheque:<br><br>IFSC Code | Account Number | Full Name<br><br>The photo should be clear. Blurred and unreadable photo may be rejected</p></center></body></html>"
            
            return ContentModel(msg: msg, title: "Cheque", imageName: "cheque")

        }
        else if id == "3" {
           //Bank Statement
            let msg = "<html><body><center><p>Use your phone camera to click a photo of the first page of your Bank Statement.<br>Please ensure that the Bank Statement uploaded is not password protected. Please make sure all the below details are mentioned on your Bank Statement:<br><br>IFSC Code | Account Number | Full Name<br><br>The photo should be clear. Blurred and unreadable photo may be rejected</p></center></body></html>"
            
            return ContentModel(msg: msg, title: "Bank Statement", imageName: "bank_statement_dialog_icon")
        }
            
        return ContentModel(msg: "", title: "", imageName: "")
    }
}

extension DocumentDetailVC: ProviderPopupDelgate {
    func providerCallBack(selectedProvider: DropDown?, number: String, fromCamera: Bool, cellIndex: Int) {
        self.selectedProvider = selectedProvider
        self.providerNumber = number
        
        if fromCamera {
            showCameraOption(index: cellIndex)
        }
        else {
            showGalleryDocumentOptions(index: cellIndex)
        }
    }
}

extension DocumentDetailVC: UploadOptionDelegate {
    
    func openGallery(index: Int) {
        self.uploadIndex = index - 1
        self.pManager = PhotoManager()
        self.pManager?.delegate = self
        self.pManager?.checkPhotoLibraryPermission(vc: self)
    }
    
    func openDocumentDirectory(index: Int) {
        CommonHandler.shared().showFloatingButton(hide: true)

        self.uploadIndex = index - 1
        let documentPickerController = UIDocumentPickerViewController(documentTypes: [String(kUTTypePDF)], in: .import)
        documentPickerController.delegate = self
        documentPickerController.allowsMultipleSelection = false
        self.present(documentPickerController, animated: true)
    }
}

extension DocumentDetailVC: PhotoManagerDelegate {
    func didFinishPickingImage(image: UIImage) {
        self.uploadDocumentOnServer(image: image)
    }
}

extension DocumentDetailVC: UIDocumentPickerDelegate {
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        self.uploadDocumentOnServer(documentURL: urls[0])
        
        CommonHandler.shared().showFloatingButton()
    }
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        self.dismiss(animated: true, completion: nil)
        
        CommonHandler.shared().showFloatingButton()
    }
}

extension DocumentDetailVC: DocNamePopupDelegate {
    func getDocName(title: String) {
        
        if let _ = self.documentsArray.first(where: { $0.documentTitleName.lowercased() == title.lowercased() }) {
            CommonAlert.shared().showAlert(message: "\(title) is already in list. Please use different name")
            return
        }
        
        documentsArray.append(DocumentUploadModel(documentField: UploadDocumentID.OTHER, documentTitleName: title))
        tableView.reloadData()
        tableView.scrollToBottom()
    }
}

extension DocumentDetailVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        
        if let _ = self.documentsArray.first(where: { $0.isRequired && $0.documentImg.isEmpty && !($0.documentField == UploadDocumentID.ID_PROOF && $0.documentTitleName == UploadDocumentsTitle.AADHAAR_NUMBER)}) {
            CommonAlert.shared().showAlert(message: "Please upload all required documents first")
            return
        }
        
        var ovdNumber = ""
        
        if let index = self.documentsArray.firstIndex(where: { $0.isRequired && $0.documentField == UploadDocumentID.ID_PROOF && $0.documentTitleName == UploadDocumentsTitle.AADHAAR_NUMBER }) {
            guard let cell: UploadDocTVCell = self.tableView.cellForRow(at: IndexPath(row: index, section: 0)) as? UploadDocTVCell else {
                return
            }
            if !cell.isTextFieldFilled() {
                CommonAlert.shared().showAlert(message: "Please fill aadhaar number first")
                return
            }
            
            ovdNumber = cell.textFieldView.getFieldValue()
        }
        
        var param: [String: Any]
        
        if landingPage == LandingPage.DOCUMENTS_ADDRESS_PROOF {
            param = ["mode" : "submiteAddressProofDoc"]
        }
        else if landingPage == LandingPage.PROFILE_PICTURE_UPLOAD {
            param = ["mode" : "profile_pic_upload"]
            
            if let productID = StoredData.shared().productID {
                param["product_id"] = productID
            }
        }
        else {
            param = ["mode" : "submitDocumentUpload"]
            
            if let productID = StoredData.shared().productID {
                param["product_id"] = productID
            }
            
            param["ovd_id"] = "1"
            param["ovd_number"] = ovdNumber
        }
                
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                    CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "libr8_6_btn_next")

                    CommonHandler.shared().navigateToScreen(id: page, response: dictionary)
                }
                else if let status = dictionary["status"] as? Bool, status == true, let page = dictionary["landing_page"] as? String {
                    CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "libr8_6_btn_next")

                    CommonHandler.shared().navigateToScreen(id: page, response: dictionary)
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

extension DocumentDetailVC : PreviewScreenViewControllerDelegate{
    func didTapOnSubmit(photo: UIImage) {
        uploadDocumentOnServer(image: photo)
    }
}

extension DocumentDetailVC : CustomPopupDelegate {
    
    func actionCallBack(fromCamera: Bool, cellIndex: Int) {
        
        if fromCamera {
            showCameraOption(index: cellIndex)
        }
        else {
            showGalleryDocumentOptions(index: cellIndex)
        }
    }
}

/*
 {"gst_status":0,"itr_status":0,"profile_pic_status":1,"permanent_status":0,"bank_statement_status":1,"id_proof_document_types":[{"document_name":"Aadhaar Card Front","id":390},{"document_name":"Pan Card","id":8}],"address_proof_document_types":null,"docs":{"pan_proof":"https:\/\/stashfin-storage-dev.s3.ap-south-1.amazonaws.com\/webroot\/document\/pan_proof\/861319\/pan-card2020-04-24-17-59-10-9688.jpg?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=AKIAU2R6AAK3KDIFK5G7%2F20200424%2Fap-south-1%2Fs3%2Faws4_request&X-Amz-Date=20200424T123325Z&X-Amz-SignedHeaders=Host&X-Amz-Expires=3600&X-Amz-Signature=d528c87da8a023c260e072868ad476753689ec160bf8a38e51acf8f545b6668a","id_proof":"","address_proof":"","income_tax_return":"","income_tax_return2":"","salary_slip1":"","salary_slip2":"","salary_slip3":"","signature":"","dcb_form":"","change_signature":"1","profile_pic":"","pan_status":"1","id_proof_status":"1","address_status":"1"},"docs_selected_sub_ids":{"address_proof_id":"","id_proof_id":""},"ovd_id":"3","ovd_number":"X0947467","status":"success","show_banking_proof":1,"landing_page":"documents_salary","stasheasy_site":"https:\/\/dev.stashfin.com\/","ovd_id_name":"Passport"}
 
 
 {"gst_status":0,"itr_status":0,"profile_pic_status":1,"permanent_status":0,"bank_statement_status":1,"docs":{"pan_proof":"","id_proof":"","address_proof":"","income_tax_return":"","income_tax_return2":"","salary_slip1":"","salary_slip2":"","salary_slip3":"","signature":"","dcb_form":"","change_signature":"1","profile_pic":""},"docs_selected_sub_ids":{"address_proof_id":"","id_proof_id":""},"ovd_id":"3","ovd_number":"X0947467","status":"success","message":"document not found","show_banking_proof":1,"landing_page":"documents_salary","stasheasy_site":"https:\/\/dev.stashfin.com\/","ovd_id_name":"Passport"}
 
 */
