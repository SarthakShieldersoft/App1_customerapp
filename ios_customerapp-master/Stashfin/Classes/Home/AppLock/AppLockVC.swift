//
//  AppLockVC.swift
//  Stashfin
//
//  Created by Mac Mini on 04/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import AudioToolbox
import LocalAuthentication
import Firebase


public enum ALConstants {
    static let duration = 0.3 // Duration of indicator filling
    static let maxPinLength = 4
}

public typealias onSuccessfulDismissCallback = (_ mode: ALMode?) -> () // Cancel dismiss will send mode as nil
public typealias onFailedAttemptCallback = (_ mode: ALMode) -> ()

public struct ALOptions { // The structure used to display the controller
    public var title: String?
    public var subtitle: String?
    public var image: UIImage?
    public var color: UIColor?
    public var onSuccessfulDismiss: onSuccessfulDismissCallback?
    public var onFailedAttempt: onFailedAttemptCallback?
    public init() {}
}

public enum ALMode { // Modes for AppLocker
    case validate
    case change
    case enterNewPin
    case deactive
    case create
    case createValidate
}

class AppLockVC: UIViewController {
    
    // MARK: - Top view
    @IBOutlet weak var photoImageView: UIImageView!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var submessageLabel: UILabel!
    @IBOutlet var pinIndicators: [Indicator]!
    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet weak var deleteButton: UIButton!
    @IBOutlet weak var forgotButton: UIButton!
    @IBOutlet weak var touchIDButton: UIButton!
    @IBOutlet weak var touchIDButtonHeight: NSLayoutConstraint!
    @IBOutlet weak var forgotButtonHeight: NSLayoutConstraint!
    
    // MARK: - Pincode
    private var onSuccessfulDismiss: onSuccessfulDismissCallback?
    private var onFailedAttempt: onFailedAttemptCallback?
    private let context = LAContext()
    private var enteredPin = "" // Entered pincode
    private var changeModeOldPin = "" // Entered pincode
    private var reservedPin = "" // Reserve pincode for confirm
    private var isFirstCreationStep = true
    private var fromDirectLogin: Bool!
    
    
    // MARK: - Start
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        forgotButton.setTitle("Forgot M-PIN", for: .normal)
        forgotButton.setUnderline()
        
        CommonHandler.shared().createMPINHeaderView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CommonHandler.shared().showFloatingButton(hide: true)

        //issue - sometimes on back this screen appears without header
        if let header = CommonHandler.shared().mpinHeaderView {
            header.isHidden = false
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        CommonHandler.shared().showFloatingButton()

        if let header = CommonHandler.shared().mpinHeaderView {
            header.isHidden = true
        }
    }
    
    private func showForgotPassword(show: Bool = true) {
        forgotButtonHeight.constant = show ? 30 : 0
        forgotButton.isHidden = !show
    }
    
    fileprivate var currentMode: ALMode = .validate {
        didSet {
            self.showTouchIDButton(show: false)
            showForgotPassword(show: false)
            
            switch currentMode {
            case .create:
                //this mode can be called either from Login(when MPIN is disabled) or from Manage MPIN screen
                messageLabel.text = "Enable M-PIN" // Your messageLabel for create mode
                submessageLabel.text = "Enable your 4-digit M-PIN to login to your app in a more secure and faster manner"
                self.manageHeader(title: "Manage M-PIN")
                
            case .createValidate:
                //this mode can be called only from Login(when MPIN is enabled and user Forgot MPIN)
                messageLabel.text = "Enable M-PIN" // Your messageLabel for create mode
                submessageLabel.text = "Enable your 4-digit M-PIN to login to your app in a more secure and faster manner"
                self.manageHeader(title: "Manage M-PIN")
                
            case .change:
                //this mode can be called only from Manage MPIN screen
                messageLabel.text = "Enter old M-PIN" // Your messageLabel for change mode
                submessageLabel.text = StoredData.shared().getPhoneNumber()
                self.manageHeader(title: "Manage M-PIN")
                self.showForgotPassword()

            case .enterNewPin:
                messageLabel.text = "Enter New M-PIN" // Your messageLabel for entering new pin in change mode
                self.manageHeader(title: "Manage M-PIN")
                
            case .deactive:
                //this mode can be called only from Manage MPIN screen
                messageLabel.text = "Disable M-PIN" // Your messageLabel for deactive mode
                submessageLabel.text = StoredData.shared().getPhoneNumber()
                self.manageHeader(title: "Disable M-PIN")
                
            case .validate:
                //this mode can be called only from Login(when MPIN is enabled)
                messageLabel.text = "Enter Stashfin M-PIN" // Your messageLabel for validate mode
                submessageLabel.text = StoredData.shared().getPhoneNumber()
                self.manageHeader(title: "Login M-PIN", showRightMenu: true)
                self.showForgotPassword()

                setTouchIDButton()
                
                cancelButton.isHidden = true
                isFirstCreationStep = false
            }
        }
    }
    
    private func manageHeader(title: String, showRightMenu: Bool = false) {
        if let header = CommonHandler.shared().mpinHeaderView {
            header.setTitleWith(line1: fromDirectLogin ? title.uppercased() : title, showRightMenu: showRightMenu, isWhiteHeader: !fromDirectLogin)
        }
    }
    
    private func drawing(isNeedClear: Bool, tag: Int? = nil) { // Fill or cancel fill for indicators
        let results = pinIndicators.filter { $0.isNeedClear == isNeedClear }
        let pinView = isNeedClear ? results.last : results.first
        pinView?.isNeedClear = !isNeedClear
        
        UIView.animate(withDuration: ALConstants.duration, animations: {
            pinView?.backgroundColor = isNeedClear ? .clear : .black
            
        }) { _ in
            isNeedClear ? self.enteredPin = String(self.enteredPin.dropLast()) : self.pincodeChecker(tag ?? 0)
        }
    }
    
    private func pincodeChecker(_ pinNumber: Int) {
        if enteredPin.count < ALConstants.maxPinLength {
            enteredPin.append("\(pinNumber)")
            if enteredPin.count == ALConstants.maxPinLength {
                switch currentMode {
                case .create, .createValidate:
                    createModeAction()
                case .change:
                    changeModeAction()
                case .enterNewPin:
                    enterNewPinChangeModeAction()
                case .deactive:
                    deactiveModeAction()
                case .validate:
                    validateModeAction()
                }
            }
        }
    }
    
    //MARK: - TouchID
    
    private func setTouchIDButton() {
        
        //To show biometric option this is mandatory to customer login at least once via mpin and when next time customer will attempt login then he will see either enable option if not enabled already or will see to login via any biometric
        
        if let custID = StoredData.shared().getCustomerID() {
            let key = "\(UserDefaultKey.LOGIN_WITH_MPIN_ONCE)_\(custID)"
            
            if let loginOnceWithMPIN = CommonUtils.shared().getDataFromSecretUserDefault(key: key) as? Bool, loginOnceWithMPIN == true {
                
                let context = LAContext()
                var error: NSError?
                
                if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
                {
                    if self.errorMessage(errorCode: error?._code).isEmpty
                    {
                        //in case there is no error - show option for TouchID/FaceID
                        touchIDButton.setCheckboxProperties(title: "Enable TouchID/FaceID for faster login", titleSelected: "Disable TouchID/FaceID")
                        self.showTouchIDButton()
                        
                        if StoredData.shared().getTouchIDStatus() {
                            //customer had enabled biometric already
                            touchIDButton.isSelected = true
                            
                            self.authenticateByTouch()
                        }
                    }
                }
            }
        }
    }
    
    private func showTouchIDButton(show: Bool = true) {
        touchIDButtonHeight.constant = show ? 50 : 0
        touchIDButton.isHidden = !show
    }
    
    @IBAction func touchIDButtonAction(_ sender: Any) {
        
        if self.touchIDButton.isSelected {
            CommonAlert.shared().showAlert(title: "Disable TouchID/FaceID", message: "Do you want to disable TouchID/FaceID login?", okTitle: "Yes", cancelTitle: "No", okAction: { (action) in
                
                self.updateBiometric(enable: false){ isSuccess in
                    if isSuccess {
                        self.touchIDButton.isSelected = !self.touchIDButton.isSelected
                        
                        StoredData.shared().setTouchIDStatus(status: false)
                    }
                }
                
            }, cancelAction: { (action) in })
        }
        else {
            CommonAlert.shared().showAlert(title: "Enable TouchID/FaceID", message: "Do you want to enable TouchID/FaceID login?", okTitle: "Yes", cancelTitle: "No", okAction: { (action) in
                
                self.updateBiometric(enable: true){ isSuccess in
                    if isSuccess {
                        self.touchIDButton.isSelected = !self.touchIDButton.isSelected
                        
                        StoredData.shared().setTouchIDStatus(status: true)

                        self.authenticateByTouch()
                    }
                }
                
            }, cancelAction: { (action) in })
        }
    }
    
    private func authenticateByTouch() {
        let reason = "Login to your Stashfin account\nPlace your finger on the device home button to verify your identity"
        
        self.context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, error in
            
            DispatchQueue.main.async {
                if(success) {
                    // TouchID/FaceID recognized success here
                    
                    if let custID = StoredData.shared().getCustomerID() {
                        let key = "\(UserDefaultKey.APP_MPIN)_\(custID)"
                        
                        if let pin = CommonUtils.shared().getDataFromSecretUserDefault(key: key) as? String {
                            self.enteredPin = pin
                            self.validateModeAction()
                        }
                    }
                }
                else {
                    //Not recognized
                    let errorMessage = self.errorMessage(errorCode: error?._code)
                    if !errorMessage.isEmpty {
                        CommonAlert.shared().showAlert(message: errorMessage)
                    }
                }
            }
        }
    }
    
    //MARK: TouchID error
    private func errorMessage(errorCode: Int?) -> String{
        
        var strMessage = ""
        
        switch errorCode {
        
        case LAError.Code.authenticationFailed.rawValue:
            strMessage = "There is a problem verifying your identity."
            
        case LAError.Code.userCancel.rawValue:
            strMessage = "" //"Authentication was canceled by user."
        
        case LAError.Code.systemCancel.rawValue:
            strMessage = "System Cancel"
            
        case LAError.Code.passcodeNotSet.rawValue:
            strMessage = "Please goto the Settings & Turn On Passcode"
            
        case LAError.Code.biometryNotAvailable.rawValue:
            strMessage = "TouchID or FaceID Not Available"
            
        case LAError.Code.biometryNotEnrolled.rawValue:
            strMessage = "TouchID or FaceID Not Enrolled"
            
        case LAError.Code.biometryLockout.rawValue:
            strMessage = "TouchID or FaceID Lockout. Please goto the Settings & Turn On Passcode"
            
        case LAError.Code.appCancel.rawValue:
            strMessage = "App Cancel"
            
        case LAError.Code.invalidContext.rawValue:
            strMessage = "TouchID or FaceID Invalid Context"
            
        default:
            strMessage = ""
            
        }
        return strMessage
    }
    
    // MARK: - Modes
    private func createModeAction() {
        if isFirstCreationStep {
            isFirstCreationStep = false
            reservedPin = enteredPin
            clearView()
            messageLabel.text = "Re-enter M-PIN"
            submessageLabel.text = ""
        }
        else {
            confirmPin()
        }
    }
    
    private func changeModeAction() {
        changeModeOldPin = enteredPin
        currentMode = .enterNewPin
        clearView()
    }
    
    private func enterNewPinChangeModeAction() {
        if enteredPin == changeModeOldPin {
            self.incorrectPinAnimation()
            clearView()
            CommonAlert.shared().showAlert(message: "Old and new M-PIN should be different")
        }
        else {
            changeMPIN(oldPin: changeModeOldPin, newPin: enteredPin){ isSuccess in
                if isSuccess {
                    if let custID = StoredData.shared().getCustomerID() {
                        let key = "\(UserDefaultKey.APP_MPIN)_\(custID)"
                        CommonUtils.shared().saveData(value: self.enteredPin, key: key)
                    }
                    
                    CommonAlert.shared().showAlert(message: "M-PIN has been changed successfully", okAction: { (action) in
                        CommonHandler.shared().currentNavController.popViewController(animated: false)
                        self.onSuccessfulDismiss?(self.currentMode)
                        self.clearView()
                    })
                }
                else {
                    self.currentMode = .change
                    self.clearView()
                    
                    self.onFailedAttempt?(self.currentMode)
                    self.incorrectPinAnimation()
                }
            }
        }
    }
    
    private func deactiveModeAction() {
        
        disableMPIN(pin: enteredPin){ isSuccess in
            if isSuccess {
                CommonAlert.shared().showAlert(message: "M-PIN has been disabled successfully", okAction: { (action) in
                    CommonHandler.shared().currentNavController.popViewController(animated: false)
                    self.onSuccessfulDismiss?(self.currentMode)
                    self.clearView()
                })
            }
            else {
                self.onFailedAttempt?(self.currentMode)
                self.incorrectPinAnimation()
            }
        }
    }
    
    private func validateModeAction() {
        
        validateMPIN(pin: enteredPin){ isSuccess in
            if isSuccess {
                
                if let custID = StoredData.shared().getCustomerID() {
                    let key1 = "\(UserDefaultKey.LOGIN_WITH_MPIN_ONCE)_\(custID)"
                    CommonUtils.shared().saveData(value: true, key: key1)
                    
                    let key2 = "\(UserDefaultKey.APP_MPIN)_\(custID)"
                    CommonUtils.shared().saveData(value: self.enteredPin, key: key2)
                }
                self.onSuccessfulDismiss?(self.currentMode)
                self.clearView()
                
                // Delay execution of block
                // Remove AppLockVC from navigation stack after delay so that when user authenticate with MPIN, user somoothly goes to Dashboard screen without seeing Login screen
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    DispatchQueue.main.async {
                        if let vc = CommonUtils.shared().getSpecificVC(targetClass: AppLockVC.self, navController: CommonHandler.shared().loginNavController), let index = CommonHandler.shared().loginNavController.viewControllers.firstIndex(of: vc)
                        {
                            CommonHandler.shared().loginNavController.viewControllers.remove(at: index)
                        }
                    }
                }

                CommonHandler.shared().showFloatingButton()
            }
            else {
                self.onFailedAttempt?(self.currentMode)
                self.incorrectPinAnimation()
            }
        }
    }
    
    private func confirmPin() {
        if enteredPin == reservedPin {
            createMPIN(pin: enteredPin){ isSuccess in
                if isSuccess {
                    if let custID = StoredData.shared().getCustomerID() {
                        let key = "\(UserDefaultKey.APP_MPIN)_\(custID)"
                        CommonUtils.shared().saveData(value: self.enteredPin, key: key)
                    }
                    
                    CommonAlert.shared().showAlert(message: "M-PIN has been set successfully", okAction: { (action) in
                        if self.currentMode == .createValidate {
                            self.currentMode = .validate
                            self.clearView()
                        }
                        else {
                            if let _ = CommonUtils.shared().getSpecificVC(targetClass: NewLoginVC.self, navController: CommonHandler.shared().currentNavController)
                            {
                                //Case1 - When M-PIN is disabled, session is active, user auto login from splash and lands to enable MPIN screen -> After enabling M-PIN user should go to Dashboard screen without seeing ManageMPinVC
                                
                                /*
                                 In stack - CommonHandler.shared().currentNavController
                                 0 : <Stashfin.SplashViewController: 0x7fd0e210b090>
                                 1 : <Stashfin.NewLoginVC: 0x7fd0f2834b70>
                                 2 : <Stashfin.ManageMPinVC: 0x7fd0e201c8b0>
                                 3 : <Stashfin.AppLockVC: 0x7fd0e1851800>
                                 */
                            }
                            else {
                                //Case2 - User logs in and visit Applock Menu and click on Enable MPIN -> After enabling M-PIN user should go back to ManageMPinVC
                                
                                /*
                                 In stack - CommonHandler.shared().currentNavController
                                 0 : <Stashfin.ManageMPinVC: 0x7fe17091c560>
                                 1 : <Stashfin.AppLockVC: 0x7fe188081600>
                                 */
                                CommonHandler.shared().currentNavController.popViewController(animated: false)
                            }
                            
                            self.onSuccessfulDismiss?(self.currentMode)
                            self.clearView()
                        }
                    })
                }
                else {
                    self.onFailedAttempt?(self.currentMode)
                    self.incorrectPinAnimation()
                    
                    self.currentMode = self.fromDirectLogin ? .createValidate : .create
                    self.isFirstCreationStep = true
                    self.clearView()
                }
            }
        }
        else {
            onFailedAttempt?(currentMode)
            incorrectPinAnimation()
        }
    }
    
    private func incorrectPinAnimation() {
        pinIndicators.forEach { view in
            view.shake(delegate: self)
            view.backgroundColor = .clear
        }
        AudioServicesPlayAlertSound(SystemSoundID(kSystemSoundID_Vibrate))
    }
    
    fileprivate func clearView() {
        enteredPin = ""
        pinIndicators.forEach { view in
            view.isNeedClear = false
            UIView.animate(withDuration: ALConstants.duration, animations: {
                view.backgroundColor = .clear
            })
        }
    }
    
    @IBAction func forgotButtonAction(_ sender: UIButton) {
        
        var options = FMPINOptions()
        options.onDismiss = { (isSuccess: Bool?) in
            if isSuccess == true {
                self.currentMode = self.fromDirectLogin ? .createValidate : .create
                self.isFirstCreationStep = true
                self.clearView()
            }
        }
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.MPIN_CHANGE.rawValue
        
        let popupView: ForgotMPINView = .fromNib()
        popupView.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height, config: options)
        CommonHandler.shared().currentNavController.view.addSubview(popupView) //keyboard creates issue as top logo partially hide inside header
        popupView.showPopup()
    }
    
    // MARK: - Keyboard
    @IBAction func keyboardPressed(_ sender: UIButton) {
        switch sender {
        case deleteButton:
            drawing(isNeedClear: true)
            
        case cancelButton:
            clearView()
            CommonHandler.shared().currentNavController.popViewController(animated: false)
            self.onSuccessfulDismiss?(nil)
            
        default:
            drawing(isNeedClear: false, tag: sender.tag)
        }
    }
}

// MARK: - CAAnimationDelegate
extension AppLockVC: CAAnimationDelegate {
    public func animationDidStop(_ anim: CAAnimation, finished flag: Bool) {
        clearView()
    }
}

// MARK: - Present
extension AppLockVC {
    // Present AppLocker
    class func openScreen(with mode: ALMode, and config: ALOptions? = nil, fromDirectLogin: Bool = false) {
        
        guard let locker = CommonUtils.shared().intializeViewController(vcIdentifier: "AppLockVC", storyboardName: Storyboard.HOME) as? AppLockVC else {
            return
        }
        
        locker.view.backgroundColor = config?.color ?? Color.LIGHTER_GRAY
        
        locker.messageLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        locker.submessageLabel.font = CustomFont.shared().GETFONT_REGULAR(18)
        locker.cancelButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(22)
        locker.deleteButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(22)
        
        locker.fromDirectLogin = fromDirectLogin
        locker.messageLabel.text = config?.title ?? "Enable PIN"
        locker.submessageLabel.text = config?.subtitle ?? ""
        locker.currentMode = mode
        locker.onSuccessfulDismiss = config?.onSuccessfulDismiss
        locker.onFailedAttempt = config?.onFailedAttempt
        
        CommonHandler.shared().currentNavController.pushViewController(locker, animated: false)
    }
}

// MARK: - Services

extension AppLockVC {
    
    private func getEncryptedSHA1PIN(pin: String) -> String {
        let str = CommonUtils.shared().getValidatedString(string: StoredData.shared().getEmail()) + pin + CommonUtils.shared().getValidatedString(string: StoredData.shared().getPhoneNumber())
        
        return Cipher.sha1(str)
    }
    
    private func getEncryptedAESPIN(pin: String) -> String {
        let str = Cipher.getRandomNumberString(4) + "#" + pin + "#" + Cipher.getRandomNumberString(4) + "#" + CommonUtils.shared().getValidatedString(string: StoredData.shared().getCustomerID()) + "#" + Cipher.getRandomNumberString(4)
        
        return Cipher.encryptPlainString(str)
    }
    
    func disableMPIN(pin: String, success:@escaping (_ isSuccess: Bool) -> Void) {
        
        let param = ["mode"         : "change_mpinstatus",
                     "mpin"         : getEncryptedSHA1PIN(pin: pin),
                     "newM_pin"     : getEncryptedAESPIN(pin: pin),
                     "mpin_status"  : "0"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            StoredData.shared().setMPINStatus(status: false)
            success(true)
            
        }, failure: { (error, responseObj) in
            
            success(false)
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
            success(false)
        })
    }
    
    func changeMPIN(oldPin: String, newPin: String, success:@escaping (_ isSuccess: Bool) -> Void) {
        
        let param = ["mode"     : "change_mpin",
                     "mpin"     : getEncryptedSHA1PIN(pin: oldPin),
                     "newmpin"  : getEncryptedSHA1PIN(pin: newPin),
                     "old_mpin" : getEncryptedAESPIN(pin: oldPin),
                     "newM_pin" : getEncryptedAESPIN(pin: newPin)]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            StoredData.shared().setMPINStatus(status: true)
            success(true)
            
        }, failure: { (error, responseObj) in
            
            success(false)
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
            success(false)
        })
    }
    
    func createMPIN(pin: String, success:@escaping (_ isSuccess: Bool) -> Void) {
        
        let param = ["mode"     : "set_mpin",
                     "newM_pin" : getEncryptedAESPIN(pin: pin)]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            StoredData.shared().setMPINStatus(status: true)
            success(true)
            
        }, failure: { (error, responseObj) in
            
            success(false)
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
            success(false)
        })
    }
    
    func validateMPIN(pin: String, success:@escaping (_ isSuccess: Bool) -> Void) {
        
        var param = ["mode"             : "validate_mpin",
                     "mpin"             : getEncryptedSHA1PIN(pin: pin),
                     "newM_pin"         : getEncryptedAESPIN(pin: pin),
                     "device_type"      : CommonUtils.shared().getSourceOS(),
                     "email"            : CommonUtils.shared().getValidatedString(string: StoredData.shared().getEmail()),
                     "device_id"        : CommonUtils.shared().getDeviceID(),
                     "device_version"   : ServiceUrl.API_VERSION,
                     "firebase_reg_id"  : CommonUtils.shared().getValidatedString(string: Messaging.messaging().fcmToken)]
        
        #if SENTINEL
        param["app_type"] = "army"
        #endif

        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: LoginModelClasses.UserModel.self) { data in
                    StoredData.shared().setLoginData(model: data)
                    StoredData.shared().setNewVirCardPopupAfterLogin(status: true)
                }
                
                Webservices.shared().updateHelpVideoStatusOnServer()
                
                //If login from other user then clear data from local for other user
                CoreDataOperations.shared().deleteAllHelpVideoDetail(ForLoggedinUser: false)
                
                success(true)
            }
            else {
                success(false)
            }
            
        }, failure: { (error, responseObj) in
            
            success(false)
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
            success(false)
        })
    }
    
    func updateBiometric(enable: Bool, success:@escaping (_ isSuccess: Bool) -> Void) {
        
        let param = ["mode"         : "update_biometric",
                     "enable"       : enable ? "1" : "0",
                     "customer_id"  : CommonUtils.shared().getValidatedString(string: StoredData.shared().getCustomerID())]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            success(true)
            
        }, failure: { (error, responseObj) in
            
            success(false)
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
            success(false)
        })
    }
}
