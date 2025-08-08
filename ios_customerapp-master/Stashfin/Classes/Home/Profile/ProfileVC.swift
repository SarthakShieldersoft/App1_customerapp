//
//  ProfileVC.swift
//  Stashfin
//
//  Created by Mac Mini on 04/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import AVFoundation

class ProfileVC: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    
    private struct SectionValueModel {
        var title: String
        var titleImage: UIImage = UIImage()
        var dataList: [KeyValueModel]
    }
    
    private var sectionModelArray: [SectionValueModel] = []
    
    private let SECTION_PROFILE_PIC = "HEADER"
    private let SECTION_DOCUMENTS   = "Documents"
    private let SECTION_AUTO_DEBIT  = "Enable Auto Debit"
    private let SECTION_VENDOR_DETAILS = "Collection Vendor Details"

    private var pManager: PhotoManager?
    private var profileData: [String : Any]?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        tableView.register(UINib(nibName: "ProfileHeaderTVCell", bundle: nil), forCellReuseIdentifier: "ProfileHeaderTVCell")
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        getProfileDetails()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.PROFILE.rawValue
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Profile")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func uploadDocumentOnServer(image: UIImage) {
        
        if let base64 = image.base64() {
            
            let param: [String: Any] = ["mode"  : "updateProfilePic",
                                        "image" : base64]
            
            Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
                
                if let dictionary = responseObj as? [String : Any] {
                    
                    if let url = dictionary["file_url"] as? String {
                        StoredData.shared().setUserProfilePicURL(url: url)
                        self.tableView.reloadData()
                    }
                }
                else {
                    CommonAlert.shared().showAlert(message: ServiceUrl.ALERT_SERVICE_ERROR)
                }
                
            }, failure: { (error, responseObj) in
                
                if let error = error {
                    CommonAlert.shared().showAlert(message: error)
                }
                
            }, noNetwork: { (noNetwork) in
                
            })
        }
    }
    
    func getProfileDetails() {
        Webservices.shared().getProfileData { responseObj in
            if let dictionary = responseObj {
                self.profileData = dictionary
                self.setTableViewData()
            }
        }
    }
    
    private func setTableViewData() {
        
        sectionModelArray.removeAll()
        sectionModelArray.append(SectionValueModel(title: SECTION_PROFILE_PIC, dataList: []))
        
        var accountDetailsArray : [KeyValueModel] = []
        var accountNumber = ""
        var bankName = ""
        var ifscCode = ""
        
        if let bankAccountDetails = self.profileData?["customerBankAccountDetail"] as? [String: Any] {
            if let val = bankAccountDetails["bank_account_number"] as? String {
                accountNumber = val
            }
            if let val = bankAccountDetails["bank_name"] as? String {
                bankName = val
            }
            if let val = bankAccountDetails["ifsc_code"] as? String {
                ifscCode = val
            }
        }
        
        accountDetailsArray.append(KeyValueModel(field: "Account Number", value: accountNumber))
        accountDetailsArray.append(KeyValueModel(field: "Bank Name", value: bankName))
        accountDetailsArray.append(KeyValueModel(field: "IFSC Code", value: ifscCode))
        
        if let bankAccountDetails = self.profileData?["customerBankAccountDetail"] as? [String: Any], let isUpdateAvailable = bankAccountDetails["isUpdateAvailable"] as? Bool, isUpdateAvailable {
            accountDetailsArray.append(KeyValueModel(field: "", value: "", isHyperLink: "Update Bank Account"))
        }
        
        sectionModelArray.append(SectionValueModel(title: "Bank Account Details",titleImage: UIImage(named: "bank_profile")!,  dataList: accountDetailsArray))
        
        var basicDetailArr: [KeyValueModel] = []
        var phone = ""
        var pan = ""
        var ovdID = ""
        var ovdNumber = ""
        
        if let custDetails = self.profileData?["customer_details"] as? [String : Any] {
            if let val = custDetails["phone"] as? String {
                phone = val
            }
            if let val = custDetails["pan_number"] as? String {
                pan = val
            }
            if let val = custDetails["ovd_id"] as? String {
                ovdID = val
            }
            if let val = custDetails["ovd_number"] as? String {
                ovdNumber = val
            }
            
            if ovdID.isEmpty && ovdNumber.isEmpty {
                ovdID = "1"
                ovdNumber = CommonUtils.shared().getValidatedString(string: custDetails["aadhar_number"])
            }
        }
        
        basicDetailArr.append(KeyValueModel(field: "Phone",
                                            value: phone))
        
        basicDetailArr.append(KeyValueModel(field: "PAN",
                                            value: pan))
        
        basicDetailArr.append(KeyValueModel(field: "OVD Number",
                                            value: "(\(getOvdDocName(id: ovdID))) " + ovdNumber))
        
        basicDetailArr.append(KeyValueModel(field: "Address",
                                            value: CommonUtils.shared().getValidatedString(string: self.profileData?["current_address"])))
        
        sectionModelArray.append(SectionValueModel(title: "Basic Info", titleImage: UIImage(named: "basic")!, dataList: basicDetailArr))
        
        
        var companyName = ""
        var designation = ""
        var email = ""
        
        if let profDetails = self.profileData?["professional_details"] as? [String : Any] {
            if let val = profDetails["company_name"] as? String {
                companyName = val
            }
            if let val = profDetails["Designation"] as? String {
                designation = val
            }
            if let val = profDetails["officeEmail"] as? String {
                email = val
            }
        }
        
        var personalDetailArr: [KeyValueModel] = []
        personalDetailArr.append(KeyValueModel(field: "Company Name",
                                               value: companyName))
        
        personalDetailArr.append(KeyValueModel(field: "Designation",
                                               value: designation))
        
        personalDetailArr.append(KeyValueModel(field: "Official Email ID",
                                               value: email))
        
        personalDetailArr.append(KeyValueModel(field: "Office Address",
                                               value:  CommonUtils.shared().getValidatedString(string: self.profileData?["office_address"])))
        
        sectionModelArray.append(SectionValueModel(title: "Professional Info", titleImage: UIImage(named: "professional")!, dataList: personalDetailArr))
        
        
        sectionModelArray.append(SectionValueModel(title: SECTION_DOCUMENTS, titleImage: UIImage(named: "doc_up")!, dataList: []))
        
        
        if self.profileData?["enable_auto_debit_status"] as? Int == 0, !StoredData.shared().isElv8User() {
            sectionModelArray.append(SectionValueModel(title: SECTION_AUTO_DEBIT, titleImage: UIImage(named: "auto_debit")!, dataList: []))
        }
        
        if let vendorDetails = self.profileData?["vendor_details"] as? [String : Any] {
            var vendorDetailsArr: [KeyValueModel] = []
                        
            if let vendorName = vendorDetails["vendor_name"] as? String {
                vendorDetailsArr.append(KeyValueModel(field: "Name", value: vendorName))
            }
            if let vendorAllocationDate = vendorDetails["vendor_allocation_date"] as? String {
                vendorDetailsArr.append(KeyValueModel(field: "Allocation Date", value: CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: vendorAllocationDate)))
            }
            
            if !vendorDetailsArr.isEmpty {
                sectionModelArray.append(SectionValueModel(title: SECTION_VENDOR_DETAILS, titleImage: UIImage(named: "vendor")!, dataList: vendorDetailsArr))
            }
        }
        
        reloadTable()
    }
    
    private func getOvdDocName(id: String?) -> String {
        
        switch id {
        case "1":
            return "Aadhaar"
            
        case "2":
            return "DL"
            
        case "3":
            return "Passport"
            
        case "4":
            return "Voter Card"
            
        default:
            return "Aadhaar"
        }
    }
    
    private func reloadTable() {
        tableView.reloadData()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: {
            self.tableView.reloadData()
        })
    }
}

extension ProfileVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return sectionModelArray.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if sectionModelArray[indexPath.row].title == SECTION_PROFILE_PIC {
            let cell = tableView.dequeueReusableCell(withIdentifier: "ProfileHeaderTVCell") as! ProfileHeaderTVCell
            cell.setProperties(delegate: self)
            return cell
        }
        else {
            let identifier = "CollapsibleTVCell_\(sectionModelArray[indexPath.row].title)"
            var cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? CollapsibleTVCell
            
            if cell == nil {
                tableView.register(UINib(nibName: "CollapsibleTVCell", bundle: nil), forCellReuseIdentifier: identifier)
                cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? CollapsibleTVCell
            }
            
            let getCallBack = (sectionModelArray[indexPath.row].title == SECTION_DOCUMENTS) || (sectionModelArray[indexPath.row].title == SECTION_AUTO_DEBIT)
            
            cell!.setProperties(title: sectionModelArray[indexPath.row].title, arrList: sectionModelArray[indexPath.row].dataList, delegate: self, isCollapsable: true, titleImage: sectionModelArray[indexPath.row].titleImage, isCallBack: getCallBack)
            
            return cell!
        }
    }
}

extension ProfileVC: CollapsibleTableViewDelegate {
    func reloadCell() {
        reloadTable()
    }
    
    func callBackToMainVC(title: String) {
        if title == SECTION_DOCUMENTS {
            let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "ProfileDocumentsVC") as? ProfileDocumentsVC {
                vc.setData(data: self.profileData)
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            }
        }
        else if title == SECTION_AUTO_DEBIT {
            CommonHandler.shared().navigateToScreen(id: LandingPage.ENACH)
        }
    }
    
    func underlineButtonCallBack() {
        if let dictionary = self.profileData?["customerBankAccountDetail"] as? [String: Any], let page = dictionary["landing_page_bank"] as? String {
            CommonHandler.shared().navigateToScreen(id: page, fromJourney: false, updateBankAccount: true, bankUpdateStatus: dictionary["bank_update_status"] as? String)
        }
    }
}

//edit button hidden from storyboard - edit photo feature not working
extension ProfileVC: ProfileHeaderTVDelegate {
    func uploadProfilePic() {
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else { return }
        
        do {
            _ = try AVCaptureDeviceInput(device: videoCaptureDevice)
            let storyBoard : UIStoryboard = UIStoryboard(name: Storyboard.USERJ2, bundle:nil)
            let vc = storyBoard.instantiateViewController(withIdentifier: "PreviewScreenViewController") as! PreviewScreenViewController
            vc.delegate = self
            CommonHandler.shared().homeNavController.pushViewController(vc , animated: true)
        }
        catch _ {
            CommonAlert.shared().showCameraPermissionAlert()
        }
    }
}

extension ProfileVC: PhotoManagerDelegate {
    func didFinishPickingImage(image: UIImage) {
        self.uploadDocumentOnServer(image: image)
    }
}

extension ProfileVC: UploadOptionDelegate {
    
    func openGallery(index: Int) {
        self.pManager = PhotoManager()
        self.pManager?.delegate = self
        self.pManager?.isCircularCropping = true
        self.pManager?.checkPhotoLibraryPermission(vc: self)
    }
    
    func openDocumentDirectory(index: Int) {
        let storyBoard : UIStoryboard = UIStoryboard(name: Storyboard.USERJ2, bundle:nil)
        let vc = storyBoard.instantiateViewController(withIdentifier: "PreviewScreenViewController") as! PreviewScreenViewController
        vc.delegate = self
        CommonHandler.shared().homeNavController.pushViewController(vc , animated: true)
        //
        //        self.pManager = PhotoManager()
        //        self.pManager?.delegate = self
        //        self.pManager?.isCircularCropping = true
        //        self.pManager?.imageUsingCameraWith(vc: self)
    }
}

extension ProfileVC : PreviewScreenViewControllerDelegate {
    
    func didTapOnSubmit(photo: UIImage) {
        self.uploadDocumentOnServer(image: photo)
    }
}
