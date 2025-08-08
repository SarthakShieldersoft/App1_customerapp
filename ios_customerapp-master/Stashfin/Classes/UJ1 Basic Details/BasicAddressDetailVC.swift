//
//  BasicAddressDetailVC.swift
//  Stashfin
//
//  Created by Mac on 16/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class BasicAddressDetailVC: UIViewController {
    
    @IBOutlet weak var pTopLbl: UILabel!
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var staticLabel: UILabel!
    @IBOutlet weak var houseNumerView: CustomTextFieldView!
    @IBOutlet weak var addressLine1View: CustomTextFieldView!
    @IBOutlet weak var addressLine2View: CustomTextFieldView!
    @IBOutlet weak var pincodeView: CustomTextFieldView!
//    @IBOutlet weak var cityLOV: LOVFieldView!
    @IBOutlet weak var cityView: CustomTextFieldView!
    @IBOutlet weak var addressTypeStaticLabel: UILabel!
    @IBOutlet weak var yesButton: UIButton!
    @IBOutlet weak var noButton: UIButton!
    @IBOutlet weak var buttonView: NextButtonView!
    
    // address fields
    @IBOutlet weak var pHouseNoView: CustomTextFieldView!
    @IBOutlet weak var pAddressL1View: CustomTextFieldView!
    @IBOutlet weak var pAddressL2View: CustomTextFieldView!
    @IBOutlet weak var pPincodeView: CustomTextFieldView!
//    @IBOutlet weak var pCityLOV: LOVFieldView!
    @IBOutlet weak var pCityView: CustomTextFieldView!
    @IBOutlet weak var pLandmarkView: CustomTextFieldView!
    
    @IBOutlet weak var cardTitleLbl: UILabel!
    @IBOutlet weak var cHouseNoView: CustomTextFieldView!
    @IBOutlet weak var cAddressL1View: CustomTextFieldView!
    @IBOutlet weak var cAddressL2View: CustomTextFieldView!
    @IBOutlet weak var cPincodeView: CustomTextFieldView!
    @IBOutlet weak var cCityLOV: LOVFieldView!
    @IBOutlet weak var cLandmarkView: CustomTextFieldView!
    
    @IBOutlet weak var cardAddressTypeView: UIView!
    @IBOutlet weak var cardAddressTypeStaticLabel: UILabel!
    @IBOutlet weak var yesButtonCardAaddress: UIButton!
    @IBOutlet weak var noButtonCardAddress: UIButton!
    
    @IBOutlet weak var cardAddressTypeView2Heighht : NSLayoutConstraint!
    @IBOutlet weak var cardAddressTypeView2 : UIView!
    @IBOutlet weak var titleLbl : UILabel!
    @IBOutlet weak var currentAddressButton : UIButton!
    @IBOutlet weak var permanentAddressButton : UIButton!
    @IBOutlet weak var otherAddressButton : UIButton!
    
    private let TAG_ADDRESS     = 1000
    private let TAG_HOUSE_NO    = 1001
    private let TAG_PINCODE     = 1002
    private let TAG_PPINCODE     = 1010
//    private let TAG_CITY        = 1003
//    private let TAG_P_STATE     = 1004
//    private let TAG_P_CITY      = 1005
//    private let TAG_C_STATE     = 1006
//    private let TAG_C_CITY      = 1007
    private let TAG_ADDRESS_1   = 1008
    private let TAG_ADDRESS_2   = 1009
    
    private var cityName: String?
    private var pCityName: String?
    
    private var textPopupView: CustomPopupView!
    private var selectedLOVDic: [String: DropDown] = [:]
    var barcodeData  : BarcodeData?
    var autoFillData : AddressAutoFillDataModel?
    private var dobPopupView: DOBUpdatePopUp!

    private let cityArray = StoredData.shared().cityMasterArray.map { $0.copy() as! DropDown }
//    private let pCityArray = StoredData.shared().cityMasterArray.map { $0.copy() as! DropDown }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
        callGetAutoFillData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.PROFILE_ADDRESS.rawValue
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "", showRightMenu: true, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func callGetAutoFillData() {
        
        var params = [String : Any]()
        params["mode"] = "get_adddress"
        
        Webservices.shared().serviceGetAutoFillData(showLoader: true , params : params) { parsedJson in
            
            if let json = parsedJson {
                self.autoFillData = json
                self.autoFillDataForAddress()
                self.autoFillDataForPAddress()

//                self.runValidationsOnAutoFillData()
//                self.runValidationsForPermanentAddress()
                if let dobMismatched = self.autoFillData?.dob_mismatch {
                    self.setupDOBPopup(dob: CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: dobMismatched))
                }
            }
        }
    }
    private func setupDOBPopup(dob: String) {
        dobPopupView = .fromNib()
        dobPopupView.setLayout(width: view.frame.size.width, height: view.frame.size.height)
        dobPopupView.setProperties(date: dob, delegate: self, typeOfDOBUpdate: DOBUpdateType.AddressDetails)
        self.view.addSubview(dobPopupView)
        dobPopupView.showPopup()
    }
    
    /*
    private func runValidationsOnAutoFillData() {
        autoFillDataForAddress()
        if let cCity = autoFillData?.current_address?.city {
            let city =  cityArray.filter { s in
                s.name.lowercased() == cCity.lowercased()
            }
            
            if !city.isEmpty, StoredData.shared().loginDataModel?.city_name?.get() == city.first?.name {
                cityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_CITY, autoFillValue: StoredData.shared().loginDataModel?.city_name?.get(), delegate: self, optionArray: cityArray, showLeftIcon: true, leftIcon: "city")
            }
        }
    }
    
    private func runValidationsForPermanentAddress() {
        autoFillDataForPAddress()
        if let pCity = autoFillData?.permanent_address?.city {
            let city =  pCityArray.filter { s in
                s.name.lowercased() == pCity.lowercased()
            }
            if !city.isEmpty {
                pCityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_P_CITY, autoFillValue: StoredData.shared().loginDataModel?.city_name?.get(), delegate: self, optionArray: pCityArray, showLeftIcon: true, leftIcon: "city")
            }
        }
    }
    */
    
    private func autoFillDataForPAddress() {
        
        if let city = autoFillData?.current_address?.city  , let cAddress = autoFillData?.current_address?.address , let cAddress1 = autoFillData?.current_address?.address1 , let cPincode = autoFillData?.current_address?.pin_code , let pCity = autoFillData?.permanent_address?.city , let pAddress = autoFillData?.permanent_address?.address , let pAddress1 = autoFillData?.permanent_address?.address1 , let pPincode = autoFillData?.permanent_address?.pin_code {
            
            
            if city == pCity , cAddress == pAddress , cAddress1 == pAddress1 , cPincode == pPincode {
                if let cAddress2 = autoFillData?.current_address?.address2  {
                    if let pAddress2 = autoFillData?.permanent_address?.address2 {
                        if cAddress2 == pAddress2 {
                            yesButton.isSelected = true
                            showHideAddressField(show: false)
                        }
                    }
                }
            }else{
                showHideAddressField(show: true)
                noButton.isSelected = false
                noButtonAction(UIButton())
            }
        }else {
            showHideAddressField(show: true)
            noButton.isSelected = true
            noButtonAction(UIButton())
            
        }
        autoFillDataForPaddress()
        
    }
    
    
    private func autoFillDataForAddress() {
        houseNumerView.setFieldValue(text:autoFillData?.current_address?.address)
        addressLine1View.setFieldValue(text: autoFillData?.current_address?.address1)
        addressLine2View.setFieldValue(text: autoFillData?.current_address?.address2)
        
        if let pincode = autoFillData?.current_address?.pin_code, !pincode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            pincodeView.setFieldValue(text:pincode)
            
            setCityFromPinCode(pincode: pincode) { cityName, fieldValue in
                self.cityView.setFieldValue(text: fieldValue)
                self.cityName = cityName
            }
        }
    }
    
    private func autoFillDataForPaddress() {
        pHouseNoView.setFieldValue(text:autoFillData?.permanent_address?.address)
        pAddressL1View.setFieldValue(text: autoFillData?.permanent_address?.address1)
        pAddressL2View.setFieldValue(text: autoFillData?.permanent_address?.address2)
        
        if let pincode = autoFillData?.permanent_address?.pin_code, !pincode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            pPincodeView.setFieldValue(text:pincode)
            
            setCityFromPinCode(pincode: pincode) { cityName, fieldValue in
                self.pCityView.setFieldValue(text: fieldValue)
                self.pCityName = cityName
            }
        }
    }
    
    private func setCityFromPinCode(pincode: String, handler: @escaping(_ cityName: String, _ fieldValue: String) -> Void) {
        Webservices.shared().getCityFromPincode(pincode: pincode) { parsedJson in
            if let dictionary = parsedJson, let city = dictionary["city_name"] as? String, let state = dictionary["state_name"] as? String {
                handler(city, "\(city) (\(state))")
            }
            else {
                handler("", "")
            }
        }
    }

    private func setupView() {
        let attributedText = NSMutableAttributedString()
        attributedText.append(NSMutableAttributedString(string: "Let's get to know you\nbetter\n\n", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(30), .foregroundColor: Color.DARK_BLUE]))
        attributedText.append(NSMutableAttributedString(string: "Enter Your\nCurrent Address", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(30), .foregroundColor: Color.DARK_BLUE]))
        staticLabel.attributedText = attributedText
        pTopLbl.textColor = Color.DARK_BLUE
        pTopLbl.font = CustomFont.shared().GETFONT_REGULAR(25)
        
        cardTitleLbl.font = CustomFont.shared().GETFONT_BOLD(19)
        cardTitleLbl.text = "Enter Card Delivery Address"
        
        houseNumerView.setProperties(placeHolder: "House/Flat No", type: .ADDRESS, delegate: self, tag: TAG_HOUSE_NO, showLeftIcon: true, leftIcon: "address")
        addressLine1View.setProperties(placeHolder: "Address Line 1", delegate: self, tag: TAG_ADDRESS_1, showLeftIcon: true, leftIcon: "address")
        addressLine2View.setProperties(placeHolder: "Address Line 2", delegate: self, tag: TAG_ADDRESS_2, showLeftIcon: true, leftIcon: "address")
        pincodeView.setProperties(placeHolder: "Pin Code", type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_location_icon")
        cityView.setProperties(placeHolder: "City (State)", type: .Text, enabled: false, showLeftIcon: true, leftIcon: "city")

        //SA-2368
//        if let pin = StoredData.shared().pinCode, !pin.isEmpty {
//            pincodeView.setFieldValue(text: pin)
//        }

//        cityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_CITY, delegate: self, optionArray: cityArray, showLeftIcon: true, leftIcon: "city")
        
        addressTypeStaticLabel.text = "Is your permanent address same as the current address?"
        addressTypeStaticLabel.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        yesButton.setTitle("Yes", for: .normal)
        yesButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        noButton.setTitle("No", for: .normal)
        noButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(18)
        cardAddressTypeView.isHidden = true
//        cardAddressTypeStaticLabel.text = "Do you want your Stashfin Card to be delivered to this address?"
//        cardAddressTypeStaticLabel.font = CustomFont.shared().GETFONT_REGULAR(18)
        
//        noButtonCardAddress.setTitle("No", for: .normal)
//        noButtonCardAddress.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(18)
        
//        yesButtonCardAaddress.setTitle("Yes", for: .normal)
//        yesButtonCardAaddress.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(18)
        
//        titleLbl.font = CustomFont.shared().GETFONT_REGULAR(18)
//        titleLbl.text = "I want my Stashfin Card to be delivered to :"
        
//        currentAddressButton.setTitle("Current Address", for: .normal)
//        permanentAddressButton.setTitle("Permanent Address", for: .normal)
//        otherAddressButton.setTitle("Other Address", for: .normal)
        
        
        if let house  = barcodeData?.house {
            houseNumerView.setFieldValue(text: house)
        }
        if let pincode  = barcodeData?.pc {
            pincodeView.setFieldValue(text: pincode)
        }
        
        var arr = [String]()
        
        if let lm = barcodeData?.lm{
            arr.append(lm)
        }
        
        if let loc = barcodeData?.loc{
            arr.append(loc)
        }
        
        if let vtc = barcodeData?.vtc{
            arr.append(vtc)
        }
        
        let str = arr.joined(separator: " ")
        
        
        var arrOfStr = [String]()
        
        if let po = barcodeData?.po{
            arrOfStr.append(po)
        }
        
        if let dist = barcodeData?.dist{
            arrOfStr.append(dist)
        }
        
        if let subdist = barcodeData?.subdist{
            arrOfStr.append(subdist)
        }
        
        let str2 = arrOfStr.joined(separator: " ")
        addressLine2View.setFieldValue(text: str2)
        addressLine1View.setFieldValue(text: str)
        
        pHouseNoView.setProperties(placeHolder: "House/Flat No", delegate: self, tag: TAG_HOUSE_NO, showLeftIcon: true, leftIcon: "address")
        pAddressL1View.setProperties(placeHolder: "Address Line-1", delegate: self, tag: TAG_ADDRESS_1, showLeftIcon: true, leftIcon: "address")
        pAddressL2View.setProperties(placeHolder: "Address Line-2", delegate: self, tag: TAG_ADDRESS_2, showLeftIcon: true, leftIcon: "address")
        pPincodeView.setProperties(placeHolder: "Pin Code", type: .Number, delegate: self, tag: TAG_PPINCODE, showLeftIcon: true, leftIcon: "pin_location_icon")
//        pCityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_P_CITY, delegate: self, optionArray: pCityArray, showLeftIcon: true, leftIcon: "city")
        pCityView.setProperties(placeHolder: "City (State)", type: .Text, enabled: false, showLeftIcon: true, leftIcon: "city")
        pLandmarkView.setProperties(placeHolder: "Landmark", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "landmark_icon")
        
//        cHouseNoView.setProperties(placeHolder: "House/Flat No", delegate: self, tag: TAG_HOUSE_NO, showLeftIcon: true, leftIcon: "address")
//        cAddressL1View.setProperties(placeHolder: "Address Line-1", delegate: self, tag: TAG_ADDRESS_1, showLeftIcon: true, leftIcon: "address")
//        cAddressL2View.setProperties(placeHolder: "Address Line-2", delegate: self, tag: TAG_ADDRESS_2, showLeftIcon: true, leftIcon: "address")
//        cPincodeView.setProperties(placeHolder: "Pin Code", type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_location_icon")
//        cCityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_C_CITY, delegate: self, optionArray: nil, showLeftIcon: true, leftIcon: "city")
//        cLandmarkView.setProperties(placeHolder: "Landmark", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "landmark_icon")
        
        buttonView.setProperties(nextBtnTitle: "Next", delegate: self)
        
        showHideAddressField()
        showCardAddressSelectionView2()
        showCardAddressDeliveryFields(show: false)
    }
    
    
    @IBAction func yesButtonAction(_ sender: UIButton) {
        yesButton.isSelected = true
        noButton.isSelected = false
        showHideAddressField()
        showCardAddressView(show: false)
//        showCardAddressSelectionView2(show: false)
//        if noButtonCardAddress.isSelected == true {
//            showCardAddressDeliveryFields(show: true)
//        }else{
//            showCardAddressDeliveryFields(show: false)
//        }
//        refereshCardSelectionButtons()
    }
    
    @IBAction func noButtonAction(_ sender: UIButton) {
        yesButton.isSelected = false
        noButton.isSelected = true
//        yesButtonCardAaddress.isSelected = false
//        noButtonCardAddress.isSelected = false
        showHideAddressField(show: true)
//        showCardAddressView(show: false)
//        showCardAddressDeliveryFields(show: false)
//        showCardAddressSelectionView2(show: false)
    }
    
    @IBAction func yesButtonActionCardAddress(_ sender: UIButton) {
        yesButtonCardAaddress.isSelected = true
        noButtonCardAddress.isSelected = false
        showCardAddressSelectionView2(show: false)
        showCardAddressDeliveryFields(show: false)
        
    }
    
    @IBAction func noButtonActionCardAddress(_ sender: UIButton) {
        yesButtonCardAaddress.isSelected = false
        noButtonCardAddress.isSelected = true
        if noButtonCardAddress.isSelected  && yesButton.isSelected{
            showCardAddressDeliveryFields(show: true)
        }else{
            showCardAddressSelectionView2(show: false)
        }
    }
    
    @IBAction func currentAddress(_ sender: UIButton) {
        currentAddressButton.isSelected = true
        otherAddressButton.isSelected = false
        permanentAddressButton.isSelected = false
        showCardAddressDeliveryFields(show: false)
    }
    
    @IBAction func permanentAddress(_ sender: UIButton) {
        currentAddressButton.isSelected = false
        otherAddressButton.isSelected = false
        permanentAddressButton.isSelected = true
        showCardAddressDeliveryFields(show: false)
    }
    
    @IBAction func otherAddress(_ sender: UIButton) {
        currentAddressButton.isSelected = false
        otherAddressButton.isSelected = true
        permanentAddressButton.isSelected = false
        showCardAddressDeliveryFields(show: true)
    }
    
    
    private func showCardAddressDeliveryFields(show:Bool) {
        refershFieldsForCardDeliveryAddress()
        cardTitleLbl.isHidden = !show
        cHouseNoView.isHidden = !show
        cAddressL1View.isHidden = !show
        cAddressL2View.isHidden = !show
        cPincodeView.isHidden = !show
        cCityLOV.isHidden = !show
        cLandmarkView.isHidden = !show
    }
    
    private func showHideAddressField(show: Bool = false) {
        refreshFields()
        pHouseNoView.isHidden = !show
        pAddressL1View.isHidden = !show
        pAddressL2View.isHidden = !show
        pPincodeView.isHidden = !show
//        pCityLOV.isHidden = !show
        pCityView.isHidden = !show
        pLandmarkView.isHidden = !show

        pTopLbl.text = show ? "Enter Your\nPermanent Address" : ""
    }
    
    private func refereshCardSelectionButtons(){
        currentAddressButton.isSelected = false
        otherAddressButton.isSelected = false
        permanentAddressButton.isSelected = false
        
    }
    
    private func showCardAddressView(show: Bool = false){
        if show == true{
            mainStackView.insertArrangedSubview(self.cardAddressTypeView , at: 7)
            cardAddressTypeView.isHidden = false
        }else{
            mainStackView.removeFully(view: cardAddressTypeView)
        }
    }
    
    private func showCardAddressSelectionView2(show : Bool = false) {
        if show == true{
            cardAddressTypeView2Heighht.constant = 200
            cardAddressTypeView2.isHidden = false
        }else{
            cardAddressTypeView2Heighht.constant = 0
            cardAddressTypeView2.isHidden = true
        }
    }
    
    private func refershFieldsForCardDeliveryAddress(){
        cHouseNoView.setFieldValue()
        cAddressL1View.setFieldValue()
        cAddressL2View.setFieldValue()
        cPincodeView.setFieldValue()
        cCityLOV.resetLOVWith(list: cityArray)
        cLandmarkView.setFieldValue()
    }
    
    private func refreshFields(){
        pHouseNoView.setFieldValue()
        pAddressL1View.setFieldValue()
        pAddressL2View.setFieldValue()
        pPincodeView.setFieldValue()
//        pCityLOV.resetLOVWith(list: pCityArray)
        pCityView.setFieldValue()
        pLandmarkView.setFieldValue()
    }
    
    private func callSubmitService() {
        
        var param: [String: Any] = ["mode"              : "basic_detail_2",
                                    "house_flat_no"     : houseNumerView.getFieldValue(),
                                    "address_line_1"    : addressLine1View.getFieldValue(),
                                    "address_line_2"    : addressLine2View.getFieldValue(),
                                    "pin_code"          : pincodeView.getFieldValue(),
                                    "city"              : CommonUtils.shared().getValidatedString(string: cityName),
                                    "landmark"          : ""]
        
        if let productID = StoredData.shared().productID {
            param["product_id"] = productID
        }
        
        var metaData: [String : Any] = ["house_flat_no"     : houseNumerView.getCopyPasteFlag(),
                                        "address_line_1"    : addressLine1View.getCopyPasteFlag(),
                                        "address_line_2"    : addressLine2View.getCopyPasteFlag(),
                                        "pin_code"          : pincodeView.getCopyPasteFlag()]

        if noButton.isSelected {
//            if permanentAddressButton.isSelected {
//                param["card_address_check"] = 2
//            }
//            else if currentAddressButton.isSelected {
//                param["card_address_check"] = 1
//            }
//            else if otherAddressButton.isSelected {
//                param["card_address_check"]     = 0
//                param["card_house_flat_no"]     = cHouseNoView.getFieldValue()
//                param["card_address_line_1"]    = cAddressL1View.getFieldValue()
//                param["card_address_line_2"]    = cAddressL2View.getFieldValue()
//                param["card_city"]              = CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_C_CITY)"]?.name)
//                param["card_pin_code"]          = cPincodeView.getFieldValue()
//                param["card_landmark"]          = cLandmarkView.getFieldValue()
//
//                metaData["c_house_flat_no"]  = cHouseNoView.getCopyPasteFlag()
//                metaData["c_address_line_1"] = cAddressL1View.getCopyPasteFlag()
//                metaData["c_address_line_2"] = cAddressL2View.getCopyPasteFlag()
//                metaData["c_pin_code"]       = cPincodeView.getCopyPasteFlag()
//                metaData["c_landmark"]       = cLandmarkView.getCopyPasteFlag()
//            }
            
            param["permanent_address_check"]    = 0
            param["permanent_house_flat_no"]    = pHouseNoView.getFieldValue()
            param["permanent_address_line_1"]   = pAddressL1View.getFieldValue()
            param["permanent_address_line_2"]   = pAddressL2View.getFieldValue()
            param["permanent_pin_code"]         = pPincodeView.getFieldValue()
            param["permanent_city"]             = CommonUtils.shared().getValidatedString(string: pCityName)
            param["permanent_landmark"]         = pLandmarkView.getFieldValue()
            
            metaData["p_house_flat_no"]     = pHouseNoView.getCopyPasteFlag()
            metaData["p_address_line_1"]    = pAddressL1View.getCopyPasteFlag()
            metaData["p_address_line_2"]    = pAddressL2View.getCopyPasteFlag()
            metaData["p_pin_code"]          = pPincodeView.getCopyPasteFlag()
            metaData["p_landmark"]          = pLandmarkView.getCopyPasteFlag()
        }
        else {
//            if yesButtonCardAaddress.isSelected{
//                param["card_address_check"] = 1
                param["permanent_address_check"] = 1
//            }
//            else
//            {
//                param["card_address_check"]         = 0
//                param["permanent_address_check"]    = 1
//                param["card_house_flat_no"]         = cHouseNoView.getFieldValue()
//                param["card_address_line_1"]        = cAddressL1View.getFieldValue()
//                param["card_address_line_2"]        = cAddressL2View.getFieldValue()
//                param["card_city"]                  = CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_C_CITY)"]?.name)
//                param["card_pin_code"]              = cPincodeView.getFieldValue()
//                param["card_landmark"]              = cLandmarkView.getFieldValue()
//
//                metaData["c_house_flat_no"]  = cHouseNoView.getCopyPasteFlag()
//                metaData["c_address_line_1"] = cAddressL1View.getCopyPasteFlag()
//                metaData["c_address_line_2"] = cAddressL2View.getCopyPasteFlag()
//                metaData["c_pin_code"]       = cPincodeView.getCopyPasteFlag()
//                metaData["c_landmark"]       = cLandmarkView.getCopyPasteFlag()
//            }
        }
        
        param["meta_data"] = CommonUtils.shared().JSONToString(jsonObject: metaData)

        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                
                if StoredData.shared().isFCR == true{
                    Webservices.shared().fetchLoginData { isSuccess in
                        if isSuccess {
                            CommonHandler.shared().navigationHandleBasedOnLoginData()
                        }
                    }
                }else{
                    if let page = dictionary["landing_page"] as? String {
                        CommonHandler.shared().navigateToScreen(id: page, response: dictionary)
                    }else{
                        CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                    }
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

extension BasicAddressDetailVC: SelectedLOVDelegate {
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        selectedLOVDic["\(btntag)"] = selectedObj
    }
}


extension BasicAddressDetailVC: CustomTFViewDelegate {
    func validateFields() {
        
    }
    
    func textFieldEditing(text: String, tag: Int) -> Bool {
        if tag == TAG_ADDRESS {
            return text.isAlphanumericSpecial && text.count <= Constants.ADDRESS_LENGTH
        }
        else if tag == TAG_HOUSE_NO {
            return text.isAlphanumericSpecial && text.count <= Constants.HOUSE_NO_LENGTH
        }
        else if tag == TAG_PINCODE || tag == TAG_PPINCODE {
            let val = text.count <= Constants.PIN_CODE_LENGTH
            
            if val {
                if text.count == Constants.PIN_CODE_LENGTH {
                    setCityFromPinCode(pincode: text) { cityName, fieldValue in
                        if tag == self.TAG_PINCODE {
                            self.cityView.setFieldValue(text: fieldValue)
                            self.cityName = cityName
                        }
                        else if tag == self.TAG_PPINCODE {
                            self.pCityView.setFieldValue(text: fieldValue)
                            self.pCityName = cityName
                        }
                    }
                }
                else {
                    if tag == self.TAG_PINCODE {
                        self.cityView.setFieldValue(text: "")
                        self.cityName = ""
                    }
                    else if tag == self.TAG_PPINCODE {
                        self.pCityView.setFieldValue(text: "")
                        self.pCityName = ""
                    }
                }
            }
            
            return val
        }
        else if tag == TAG_ADDRESS_1 {
            return text.count <= Constants.ADDRESS_LENGTH
        } else if tag == TAG_ADDRESS_2 {
            return text.count <= Constants.ADDRESS_LENGTH_2
        }
        return true
    }
    
    func addressInfo() {
        if self.textPopupView == nil {
            self.textPopupView = .fromNib()
            self.textPopupView?.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.textPopupView?.setProperties(title: "Address Format", message: StoredData.shared().sampleAddress())
            self.view.addSubview(self.textPopupView)
        }
        self.textPopupView.showPopup()
    }
}

extension BasicAddressDetailVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if !houseNumerView.getFieldValue().isEmpty && houseNumerView.getFieldValue().count < 2 {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_HOUSE_FLAT)
            return
        }
        else if addressLine1View.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ADDRESS_1)
            return
        }
        else if pincodeView.getFieldValue().count < Constants.PIN_CODE_LENGTH {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PIN)
            return
        }
//        else if selectedLOVDic["\(TAG_CITY)"]?.name == nil {
//            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CITY)
//            return
//        }
        
        if noButton.isSelected {
            if !pHouseNoView.getFieldValue().isEmpty && pHouseNoView.getFieldValue().count < 2 {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_HOUSE_FLAT)
                return
            }
            else if pAddressL1View.getFieldValue().isEmpty {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ADDRESS_1)
                return
            }
            else if pPincodeView.getFieldValue().count < Constants.PIN_CODE_LENGTH {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PIN)
                return
            }
//            else if selectedLOVDic["\(TAG_P_CITY)"]?.name == nil {
//                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CITY)
//                return
//            }
            else if pLandmarkView.getFieldValue().isEmpty {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_LANDMARK)
                return
            }
            else if pLandmarkView.getFieldValue().count < Constants.LANDMARK_MIN_LENGTH {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_LANDMARK_LESS_10)
                return
            }
        }
        else {
            if !yesButton.isSelected {
                CommonAlert.shared().showAlert(message: ToastMessages.SELECT_PERMANENT_ADDRESS)
                return
            }
            
//            if !yesButtonCardAaddress.isSelected && !noButtonCardAddress.isSelected {
//                CommonAlert.shared().showAlert(message: ToastMessages.SELECT_CARD_DELIVERY_ADDRESS)
//                return
//            }
        }
        
        /*
        if noButton.isSelected{
            if !permanentAddressButton.isSelected , !currentAddressButton.isSelected ,  !otherAddressButton.isSelected {
                CommonAlert.shared().showAlert(message: ToastMessages.SELECT_CARD_DELIVERY_ADDRESS)
                return
            }
        }
        
        if otherAddressButton.isSelected || noButtonCardAddress.isSelected {

            if !cHouseNoView.getFieldValue().isEmpty && cHouseNoView.getFieldValue().count < 2 {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_HOUSE_FLAT)
                return
            }
            else if cAddressL1View.getFieldValue().isEmpty {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ADDRESS_1)
                return
            }
            else if cPincodeView.getFieldValue().count < Constants.PIN_CODE_LENGTH {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PIN)
                return
            }
            else if selectedLOVDic["\(TAG_C_CITY)"]?.name == nil {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CITY)
                return
            }
            else if cLandmarkView.getFieldValue().isEmpty {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_LANDMARK)
                return
            }
            else if cLandmarkView.getFieldValue().count < Constants.LANDMARK_MIN_LENGTH {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_LANDMARK_LESS_10)
                return
            }
        }
        */
        
        callSubmitService()
    }
}

extension BasicAddressDetailVC: DOBUpdatePopUpDelegate {
    func onPressedConfirm(dob: String) {
        dobPopupView.setProperties(date: dob, delegate: self, typeOfDOBUpdate: DOBUpdateType.AddressDetails)
        self.view.addSubview(dobPopupView)
        dobPopupView.showPopup()
    }
}
