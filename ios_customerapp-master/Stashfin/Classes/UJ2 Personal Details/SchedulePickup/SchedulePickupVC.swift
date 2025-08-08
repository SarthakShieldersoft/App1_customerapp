//
//  SchedulePickupVC.swift
//  Stashfin
//
//  Created by Mac on 21/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import GoogleMaps

class SchedulePickupVC: UIViewController {
    
    @IBOutlet weak var staticLabel1: UILabel!
    @IBOutlet weak var locationAddressLabel: UILabel!
    @IBOutlet weak var instructionView: CustomTextFieldView!
    
    @IBOutlet weak var dateView: CustomTextFieldView!
    @IBOutlet weak var timeLOV: LOVFieldView!
    
    @IBOutlet weak var staticLabel2: UILabel!
    @IBOutlet weak var downloadButton: UIButton!
    @IBOutlet weak var buttonView: NextButtonView!
    
    private let TAG_TIME = 1000
    
    private var selectedLOVDic: [String: DropDown] = [:]
    private var address: String?
    private var coordinates: CLLocationCoordinate2D?
    private var pdfURL: String?
    private var isFormDownloadClicked = false
    
    private var textPopupView: CustomPopupView!
    private var selectedTimeSlot: DropDown?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showRightMenu: true, showReferIcon: true, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    func setData(data: [String : Any]?) {
        
        if let data = data {
            self.address = "\(CommonUtils.shared().getValidatedString(string: data["address"])), \(CommonUtils.shared().getValidatedString(string: data["landmark"])), \(CommonUtils.shared().getValidatedString(string: data["city_name"])), \(CommonUtils.shared().getValidatedString(string: data["state_name"])), \(CommonUtils.shared().getValidatedString(string: data["pincode"]))"
            
            if let alinks = data["agreement_links"] as? [String : Any], let link = alinks["applicant_pdf_url"] as? String {
                self.pdfURL = CommonUtils.shared().getValidatedString(string: link)
            }
        }
        else {
            if let loginData = StoredData.shared().loginDataModel {
                self.address = "\(CommonUtils.shared().getValidatedString(string: loginData.house_flat_no)), \(CommonUtils.shared().getValidatedString(string: loginData.address_line_1)), \(CommonUtils.shared().getValidatedString(string: loginData.address_line_2)), \(CommonUtils.shared().getValidatedString(string: loginData.landmark)), \(CommonUtils.shared().getValidatedString(string: loginData.city_name)), \(CommonUtils.shared().getValidatedString(string: loginData.state_name)), \(CommonUtils.shared().getValidatedString(string: loginData.pincode))"
                
                self.pdfURL = CommonUtils.shared().getValidatedString(string: loginData.agreement_links?.applicant_pdf_url)
            }
        }
    }
    
    func update(address: String?, coordinates: CLLocationCoordinate2D? = nil) {
        self.address = address
        self.coordinates = coordinates
        
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: "Address\n",
                                                       attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(19)]))
        
        fullAttributedString.append(NSAttributedString(string: CommonUtils.shared().getValidatedString(string: self.address),
                                                       attributes: [.font: CustomFont.shared().GETFONT_REGULAR(19)]))
        
        locationAddressLabel.attributedText = fullAttributedString
    }
    
    private func setupView() {
        
        buttonView.setProperties(nextBtnTitle: "Schedule Pickup", delegate: self)
        
        staticLabel1.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        staticLabel2.font = CustomFont.shared().GETFONT_REGULAR(15)
        setDownloadButtonProperty()
        
        staticLabel1.text = "Schedule Your Pickup"
        staticLabel2.text = "Download, Print and Sign the Credit Facility Application Form. If your information is incorrect on the downloaded documents please contact our customer support team."
        
        update(address: self.address)
        
        instructionView.setProperties(placeHolder: "Instruction for field agent", showLeftIcon: true, leftIcon: "current_address")
        
        dateView.setProperties(placeHolder: "Date", type: .DATE, delegate: self, minimumDate: getMinDateAvailable(), maximumDate: Date().getFutureDateBy(days: 3), showLeftIcon: true, showRightIcon: true, leftIcon: "current_address")
        
        timeLOV.setLOVProperties(lovListTitle: "Time", tag: TAG_TIME, delegate: self, optionArray: StoredData.shared().timeSlotDropDownArray(), enable: false, showLeftIcon: true, leftIcon: "time")
        
        //Show Pickup location first
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            DispatchQueue.main.async {
                self.locationButtonAction(Any.self)
            }
        }
        
        CommonHandler.shared().addDraggableHelpButtonWith(pageName: .map_pickup)
    }
    
    private func getMinDateAvailable() -> Date {
        if getAvailableSlots().isEmpty {
            return Date().getFutureDateBy(days: 1)
        }
        else {
            return Date()
        }
    }
    
    private func getAvailableSlots() -> [DropDown] {
        return StoredData.shared().timeSlotDropDownArray().filter({
            if let code = Int($0.code), let currentHour = Int(Date().hour) {
                return code >= (currentHour + 4)
            }
            else {
                return false
            }
        })
    }
    
    private func setDownloadButtonProperty() {
        
        downloadButton.setTitle("Download Form", for: .normal)
        downloadButton.setImage(UIImage(named: "download"), for: .normal)
        downloadButton.layer.cornerRadius = 22.5
        downloadButton.layer.borderWidth = 1
        downloadButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(17)
        downloadButton.setTitleColor(.black, for: .normal)
        downloadButton.layer.borderColor = UIColor.black.cgColor
        downloadButton.backgroundColor = .white
    }
    
    private func getLocationFromAddress() {
        
        if let address = self.address {
            CLGeocoder().geocodeAddressString(address, completionHandler: {(placemarks, error) -> Void in
                
                if let placemark = placemarks?.first {
                    self.callPickupService(coordinates: placemark.location!.coordinate)
                }
                else {
                    self.callPickupService()
                }
            })
        }
        else {
            self.callPickupService()
        }
    }
    
    private func showConfirmationPopup() {
        
        var instruction = ""
        if !instructionView.getFieldValue().isEmpty {
            instruction = "<p><strong>Instructions: </strong>\(instructionView.getFieldValue())</p>"
        }
        
        var label1 = ""
        if let occupation = StoredData.shared().loginDataModel?.occupation, occupation.get().lowercased() == "salaried" {
            label1 = "Salary Account Cheque"
        }
        else {
            label1 = "Business Account Cheque"
        }
        
        let htmlStr = """
        <html><body>
        <p><strong>Address: </strong>\(self.address ?? "")</p>
        \(instruction)
        <table align='left' border='0' cellpadding='1' cellspacing='1' style='width: 100%;'>
            <tbody>
                <tr>
                    <td style='text-align: center;'><strong>Time</strong></td>
                    <td style='text-align: center;'><strong>Date</strong></td>
                </tr>
                <tr>
                    <td style='text-align: center;'>\(dateView.getFieldValue())</td>
                    <td style='text-align: center;'>\(CommonUtils.shared().getValidatedString(string: self.selectedTimeSlot?.name))</td>
                </tr>
            </tbody>
        </table>
        <br>
        <center>
        <p><strong>Aadhaar Card  |  PAN Card  |  \(label1)</strong></p>
        <p><strong>Credit Facility Application Form</strong></p>
        <p>The Credit Facility Application Form has been sent to your registered E-mail ID. Please be available at the pickup location at your scheduled time with the required documents (including signed <strong>Credit Facility Application Form</strong>). Our first attempt at document pickup is complimentary. For every subsequent attempt at document pickup, you will be charged \("250".formatCurrency) extra.</p>
        <p>*Your pickup will not be possible before uploading your digital signature</p>
        </center>
        </body></html>
        """
        
        if self.textPopupView == nil {
            self.textPopupView = .fromNib()
            self.textPopupView?.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.view.addSubview(self.textPopupView)
        }
        
        self.textPopupView?.setProperties(title: "", message: htmlStr, delegate: self, showCloseButton: true, showHeaderImage: true, headerImage: "pickup_confirm", nextButtonTitle: "Confirm")
        self.textPopupView.showPopup()
    }
    
    private func callPickupService(coordinates: CLLocationCoordinate2D? = CLLocationCoordinate2D(latitude: 0.0, longitude: 0.0)) {
        
        var param: [String: Any] = ["mode"          : "pickup_details",
                                    "date"          : CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: dateView.getFieldValue(), outputFormat: Constants.DATE_FORMAT_SERVICE),
                                    "time_slot"     : CommonUtils.shared().getValidatedString(string: self.selectedTimeSlot?.name),
                                    "instruction"   : instructionView.getFieldValue(),
                                    "latitude"      : "\(coordinates!.latitude)",
                                    "longitude"     : "\(coordinates!.longitude)"]
        
        let metaData: [String : Any] = ["instruction" : instructionView.getCopyPasteFlag()]

        param["meta_data"] = CommonUtils.shared().JSONToString(jsonObject: metaData)

        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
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
    
    @IBAction func downloadButtonAction(_ sender: Any) {
        if let pdfURL = self.pdfURL, let url = URL(string: pdfURL) {
            isFormDownloadClicked = true
            UIApplication.shared.open(url, options: [:])
        }
    }
    
    @IBAction func locationButtonAction(_ sender: Any) {
        let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
        
        if let vc = st.instantiateViewController(withIdentifier: "PickupLocationVC") as? PickupLocationVC {
            vc.setData(address: self.address, coordinates: self.coordinates)
            CommonHandler.shared().loginNavController.pushViewController(vc, animated: true)
        }
    }
}

extension SchedulePickupVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if dateView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: "Please select pickup date")
            return
        }
        
        self.selectedTimeSlot = selectedLOVDic["\(TAG_TIME)"]
        
        if self.selectedTimeSlot == nil {
            CommonAlert.shared().showAlert(message: "Please select time slot")
            return
        }
        
        if !isFormDownloadClicked {
            let htmlStr = "<html><body><p>You are required to download, print and sign the Credit Facility Application Form and hand it over to our Field Executive at the time of your scheduled Document Pickup.</p></body></html>"
            
            if self.textPopupView == nil {
                self.textPopupView = .fromNib()
                self.textPopupView?.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                self.view.addSubview(self.textPopupView)
            }
            
            self.textPopupView?.setProperties(title: "Alert!", message: htmlStr, showHeaderImage: true, headerImage: "exclamation", nextButtonTitle: "OK")
            self.textPopupView.showPopup()
            
            return
        }
        
        showConfirmationPopup()
    }
}


extension SchedulePickupVC: CustomTFViewDelegate {
    func validateFields() {
        if !dateView.getFieldValue().isEmpty {
            if let date = CustomDateFormatter.shared().getRespectiveDateFromString(inputString: dateView.getFieldValue()), date.getDaysDifference(toDate: Date()) == 0 {
                timeLOV.resetLOVWith(list: getAvailableSlots())
            }
            else {
                timeLOV.resetLOVWith(list: StoredData.shared().timeSlotDropDownArray())
            }
            
            selectedLOVDic["\(TAG_TIME)"] = nil
            timeLOV.enableLOV()
        }
    }
}

extension SchedulePickupVC: SelectedLOVDelegate {
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        selectedLOVDic["\(btntag)"] = selectedObj
    }
}


extension SchedulePickupVC: CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        if let coordinates = self.coordinates {
            self.callPickupService(coordinates: coordinates)
        }
        else {
            self.getLocationFromAddress()
        }
    }
}
