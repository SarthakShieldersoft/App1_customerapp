//
//  UploadDocTVCell.swift
//  Stashfin
//
//  Created by Mac on 19/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

protocol UploadDocDelegate {
    func showGalleryDocumentOptions(index: Int)
    func showCameraOption(index: Int)
    func addNewDocButtonAction()
    func showProviderPopupView(array: [DropDown]?, title: String, tfPlaceholder: String, fromCamera: Bool, cellIndex: Int)
    func showBankingPopupView(id: String, fromCamera: Bool, cellIndex: Int)
}

class UploadDocTVCell: UITableViewCell {
    
    @IBOutlet weak var kycLabel: UILabel!
    @IBOutlet weak var kycDescriptionLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    
    @IBOutlet weak var infoButtonWidth: NSLayoutConstraint!

    @IBOutlet weak var docPreview: UIView!
    @IBOutlet weak var docImageView: UIImageView!
    
    @IBOutlet weak var textFieldView: CustomTextFieldView!
    
    @IBOutlet weak var documentTypeLOV: LOVFieldView!
    
    @IBOutlet weak var takePhotoButton: UIButton!
    @IBOutlet weak var uploadButton: UIButton!
    @IBOutlet weak var takePhotoButtonWidth: NSLayoutConstraint!
    
    @IBOutlet weak var descriptionTextView: UITextView!
    @IBOutlet weak var addNewDocButton: UIButton!
    @IBOutlet weak var addNewDocButtonHeight: NSLayoutConstraint!
    
    private var delegate: UploadDocDelegate?
    private var pManager: PhotoManager?
    private var index: Int!
    private var titleName = ""
    private var selectedDoc: DropDown?
    
    struct ProviderModel: Codable {
        let service_provider: String
        let code: String
    }
    
    func setProperties(delegate: UploadDocDelegate, isMandatory: Bool = false, dataObj: DocumentUploadModel, showKYCDescription: Bool = false, showAddressDescription: Bool = false, showAddDocButton: Bool = false, index: Int) {
        
        self.delegate = delegate
        self.index = index
        
        titleLabel.font = CustomFont.shared().GETFONT_BOLD(20)
        docPreview.layer.borderWidth = 1
        docPreview.layer.borderColor = UIColor.lightGray.cgColor
        
        takePhotoButton.layer.borderWidth = 1
        takePhotoButton.layer.borderColor = UIColor.lightGray.cgColor
        takePhotoButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(17)
        takePhotoButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -15, bottom: 0, right: 0)
        takePhotoButton.setImage(UIImage(named: "doc_camera"), for: .normal)
        takePhotoButton.setTitleColor(.black, for: .normal)
        takePhotoButton.setTitleColor(.lightGray, for: .disabled)
        
        titleName = dataObj.documentTitleName
        
        if titleName == UploadDocumentsTitle.CURR_ADD_PROOF_1 || titleName == UploadDocumentsTitle.CURR_ADD_PROOF_2 || titleName == UploadDocumentsTitle.PERMANENT_ADD || titleName == UploadDocumentsTitle.UTILITY_BILL || titleName == UploadDocumentsTitle.BANKING_PROOF
        {
            var array: [DropDown]
            
            if titleName == UploadDocumentsTitle.UTILITY_BILL {
                array = StoredData.shared().utilityBillDropDownArray()
            }
            else if titleName == UploadDocumentsTitle.BANKING_PROOF {
                array = StoredData.shared().bankingProofDropDownArray()
            }
            else {
                array = StoredData.shared().addressOptionsDropDownArray()
            }
            
            var autoFillVal = array.first?.name
            
            if dataObj.documentName.contains(" - ")
            {
                let arr = dataObj.documentName.components(separatedBy: " - ")
                autoFillVal =  arr.first ?? ""
            }
            
            documentTypeLOV.isHidden = false
            
            documentTypeLOV.setLOVProperties(lovListTitle: titleName, tag: 101, autoFillValue: autoFillVal, delegate: self, optionArray: array)
        }
        else {
            documentTypeLOV.isHidden = true
        }
        
        if titleName == UploadDocumentsTitle.AADHAAR_CARD_FRONT || titleName == UploadDocumentsTitle.AADHAAR_NUMBER {
            textFieldView.isHidden = false
            
            textFieldView.setProperties(placeHolder: "Enter Aadhaar Number", type: .AADHAAR, removeTopMargin: true, showRightIcon: true)
            textFieldView.setFieldTitle(title: "")
            
            if !dataObj.documentName.isEmpty
            {
                textFieldView.setFieldValue(text: dataObj.documentName)
                textFieldView.enableTextField(isEnabled: dataObj.reUpload)
            }
        }
        else {
            textFieldView.isHidden = true
        }
        
        if dataObj.documentField == UploadDocumentID.PROFILE_PIC || dataObj.documentField == UploadDocumentID.PAN_PROOF {
            //Selfie - only rounded
            docImageView.layer.cornerRadius = (dataObj.documentField == UploadDocumentID.PROFILE_PIC) ? docImageView.frame.size.height/2 : 0
            docImageView.contentMode = (dataObj.documentField == UploadDocumentID.PROFILE_PIC) ? .scaleAspectFill : .scaleAspectFit

            takePhotoButtonWidth = takePhotoButtonWidth.changeMultiplier(multiplier: 1.0)
            uploadButton.isHidden = true
        }
        else {
            docImageView.layer.cornerRadius = 0
            docImageView.contentMode = .scaleAspectFit

            takePhotoButtonWidth = takePhotoButtonWidth.changeMultiplier(multiplier: 0.5)
            
            uploadButton.isHidden = false
            uploadButton.layer.borderWidth = 1
            uploadButton.layer.borderColor = UIColor.lightGray.cgColor
            uploadButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(17)
            uploadButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -15, bottom: 0, right: 0)
            uploadButton.setImage(UIImage(named: "doc_upload"), for: .normal)
            uploadButton.setTitleColor(.black, for: .normal)
            uploadButton.setTitleColor(.lightGray, for: .disabled)
        }

        if !dataObj.documentImg.isEmpty {
            
            if dataObj.documentImg.contains(".jpg?") || dataObj.documentImg.contains(".jpeg?") || dataObj.documentImg.contains(".png?") {
                docImageView.sd_setImage(with: URL(string: dataObj.documentImg), placeholderImage: UIImage(named: dataObj.placeholderImg))
            }
            else {
                docImageView.image = UIImage(named: "pdfDoc")
            }
            
            if !dataObj.reUpload {
                takePhotoButton.isEnabled = false
                uploadButton.isEnabled = false
                
                documentTypeLOV.enableLOV(isEnable: false)
                textFieldView.enableTextField(isEnabled: false)
                
                takePhotoButton.setTitle("Take Photo", for: .normal)
                uploadButton.setTitle("Upload", for: .normal)
            }
            else {
                takePhotoButton.isEnabled = true
                uploadButton.isEnabled = true
                
                takePhotoButton.setTitle("Retake Photo", for: .normal)
                uploadButton.setTitle("Reupload", for: .normal)
            }
        }
        else {
            docImageView.image = UIImage(named: dataObj.placeholderImg)
            takePhotoButton.isEnabled = true
            uploadButton.isEnabled = true
            
            takePhotoButton.setTitle("Take Photo", for: .normal)
            uploadButton.setTitle("Upload", for: .normal)
        }
        
        if titleName == UploadDocumentsTitle.AADHAAR_NUMBER {
            infoButtonWidth.constant = 30
            docPreview.isHidden = true
        }
        else {
            infoButtonWidth.constant = 0
            docPreview.isHidden = false
        }

        descriptionTextView.isHidden = !showAddressDescription
        addNewDocButton.isHidden = !showAddDocButton
        addNewDocButtonHeight.constant = showAddDocButton ? 55 : 0

//        if showAddressDescription {
//            descriptionTextView.font = CustomFont.shared().GETFONT_REGULAR(14)
//            descriptionTextView.text = """
//
//            * if your current address does not match with your Aadhaar card, upload one more current address proof.
//            * If you have multiple pages for a single document, please upload it in a single PDF.
//
//            """
//        }
//        else {
//            descriptionTextView.text = ""
//        }
        
        if showAddDocButton {
            addNewDocButton.setTitle("Add additional documents", for: .normal)
            addNewDocButton.titleLabel?.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        }
        
        if showKYCDescription {
            kycLabel.font = CustomFont.shared().GETFONT_BOLD(30)
            kycLabel.textColor = Color.DARK_BLUE
            kycDescriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
            
#if SENTINEL
            kycLabel.text = "KYC documents"
#elseif STASHFIN
            kycLabel.text = "Almost there! Please help us with your KYC documents"
#endif
            
            kycDescriptionLabel.text = "Ensure you are taking clear photos of all the documents. A blurred and unreadable photo may be rejected\n"
        }
        else {
            kycLabel.text = ""
            kycDescriptionLabel.text = ""
        }
        
        let formattedString = NSMutableAttributedString()
        formattedString
            .attributedText("\(index). \(titleName)", color: .black, font: titleLabel.font)

        if dataObj.isRequired {
            formattedString
                .attributedText(" *",color: Color.DARK_RED ,font: titleLabel.font)
        }
        
        if titleName == UploadDocumentsTitle.BANKING_PROOF {
            formattedString
                .attributedText("\n\nIt is mandatory to provide a Banking Proof which has the IFSC Code, Account Number and Full Name clearly visible on it.", color: .gray, font: CustomFont.shared().GETFONT_REGULAR(17))
        }

        titleLabel.attributedText = formattedString
    }
    
    func getSelectedDoc() -> DropDown? {
        return self.selectedDoc
    }
    
    @IBAction func infoButtonClicked(_ sender: UIButton) {
        let productName = Bundle.main.infoDictionary?["CFBundleDisplayName"] as? String ?? "Stashfin"

        CommonAlert.shared().showAlert(message: "\(productName) keeps all your information encrypted and safe")
    }
    
    @IBAction func takePhotoButtonAction(_ sender: Any) {
        
        if isLOVSelected() && isTextFieldFilled() {
            if haveUtilityProviders() {
                handleUtilityProviders(fromCamera: true)
            }
            else if checkBankingProofs() {
                handleBankingPopups(fromCamera: true)
            }
            else {
                delegate?.showCameraOption(index: index)
            }
        }
    }
    
    @IBAction func uploadButtonAction(_ sender: Any) {
        
        if isLOVSelected() && isTextFieldFilled() {
            if haveUtilityProviders() {
                handleUtilityProviders(fromCamera: false)
            }
            else if checkBankingProofs() {
                handleBankingPopups(fromCamera: false)
            }
            else {
                delegate?.showGalleryDocumentOptions(index: index)
            }
        }
    }
    
    func isTextFieldFilled() -> Bool {
        let text = textFieldView.getFieldValue()
        
        if !textFieldView.isHidden {
            if text.isEmpty {
                CommonAlert.shared().showAlert(message: "Please enter Aadhaar Number")
                return false
            }
            else if text.isNumeric, text.count < Constants.AADHAR_LENGTH {
                CommonAlert.shared().showAlert(message: "Invalid Aadhaar Number")
                return false
            }
        }
        
        return true
    }
    
    private func isLOVSelected() -> Bool {
        if !documentTypeLOV.isHidden, getSelectedDoc()?.code == "Select Document" {
            CommonAlert.shared().showAlert(message: "Please select document first")
            return false
        }
        
        return true
    }
    
    @IBAction func addNewDocButtonAction(_ sender: Any) {
        delegate?.addNewDocButtonAction()
    }
    
    private func showProviderPopup(list: [ProviderModel]? = nil, title: String, tfPlaceholder: String, fromCamera: Bool) {
        
        var array: [DropDown]? = nil
        
        if let list = list {
            array = list.map { (model) -> DropDown in
                return DropDown(code: model.code, name: model.service_provider)
            }
        }
        
        delegate?.showProviderPopupView(array: array, title: title, tfPlaceholder: tfPlaceholder, fromCamera: fromCamera, cellIndex: index)
    }
    
    private func handleUtilityProviders(fromCamera: Bool)
    {
        if let name = getSelectedDoc()?.name {
            //For Electricity and Piped Gas we need to show provider array

            if let id = getSelectedDoc()?.id, id == "1" || id == "2"
            {
                self.getProviderList(provider_type: id) { (list) in
                    
                    if id == "1" {
                        self.showProviderPopup(list: list, title: name, tfPlaceholder: "Enter Consumer Number", fromCamera: fromCamera)
                    }
                    else {
                        self.showProviderPopup(list: list, title: name, tfPlaceholder: "Enter Business Partner Number", fromCamera: fromCamera)
                    }
                }
            }
            else {
                showProviderPopup(title: name, tfPlaceholder: "Enter LPG Consumer ID", fromCamera: fromCamera)
            }
        }
    }
    
    private func handleBankingPopups(fromCamera: Bool)
    {
        if let id = getSelectedDoc()?.id {
            delegate?.showBankingPopupView(id: id, fromCamera: fromCamera, cellIndex: index)
        }
    }
    
    private func checkBankingProofs() -> Bool {
        
        //We have to show respective popup only for Passbook, Cheque and Bank Statement, it's static value will be 1,2,3
        if titleName == UploadDocumentsTitle.BANKING_PROOF, let id = getSelectedDoc()?.id, id == "1" || id == "2" || id == "3" {
            return true
        }
        
        return false
    }
    
    private func haveUtilityProviders() -> Bool {
        
        //We are having provider only for Electricity, Piped Gas and LPG Receipt, it's static value will be 1,2,3
        if titleName == UploadDocumentsTitle.UTILITY_BILL, let id = getSelectedDoc()?.id, id == "1" || id == "2" || id == "3" {
            return true
        }
        
        return false
    }
    
    private func getProviderList(provider_type: String, success:@escaping (_ list: [ProviderModel]) -> Void) {
        
        var providerList = [ProviderModel]()

        let param = ["mode"             : "get_utility_provider",
                     "provider_type"    : provider_type]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let payments = dictionary["provider_list"] as? [[String: Any]] {
                
                CommonUtils.shared().JSONtoModel(jsonObject: payments, type: [ProviderModel].self) { data in
                    providerList.append(contentsOf: data)
                }
            }
            
            success(providerList)

        }, failure: { (error, responseObj) in
            
            success(providerList)

            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
            success(providerList)
        })
    }
}

extension UploadDocTVCell: SelectedLOVDelegate {
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        self.selectedDoc = selectedObj
    }
}

