//
//  NFCScannerVC.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 09/01/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import CoreNFC
import UIKit

@available(iOS 13.0, *)
class NFCScannerVC: UIViewController {
    @IBOutlet weak var startScanBtn: NextButtonView!
    @IBOutlet weak var msgLbl: UILabel!
    
    private var session: NFCTagReaderSession?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        setProperties()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false, showRightMenu: false, showNotificationIcon: false, showReferIcon: false, isTransparentHeader: true)
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showBack: true, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
                
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setProperties(){
        msgLbl.text = "Tap the nearest\n#Stashtag"
        msgLbl.textColor = .darkGray
        msgLbl.font = CustomFont.shared().GETFONT_BOLD(27)
        
        startScanBtn.setProperties(nextBtnTitle: "Start Scan", delegate: self)
    }
    
    private func fetchMessage(tagid: String){
        
        let param: [String : Any] = ["mode"         : "nfc_data",
                                     "nfc_tag"      : tagid,
                                     "nfc_data"     : ["tag_id" : tagid,
                                                       "msg"    : ""]]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? Bool, status == true, let tagData = dictionary["tag_data"] as? String {
                    if let data = tagData.data(using: .utf8) {
                        CommonUtils.shared().dataToJSON(data: data) { json in
                            if let message = json["message"] as? String {
                                self.showSuccessScreen(message: message)
                            }
                        }
                    }
                }
                else {
                    ToastBannerUtils.shared().showBanner(msg: CommonUtils.shared().getValidatedString(string: dictionary["message"] as? String), duration: 6.0)
                }
            }
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func showSuccessScreen(message: String) {
        // Delay execution of block
        // Remove NFCScannerVC from navigation stack after delay so that when user moves to ThankYouVC and click "Go to Home" button, user lands on First screen
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            DispatchQueue.main.async {
                if let vc = CommonUtils.shared().getSpecificVC(targetClass: NFCScannerVC.self, navController: CommonHandler.shared().currentNavController), let index = CommonHandler.shared().currentNavController.viewControllers.firstIndex(of: vc)
                {
                    CommonHandler.shared().currentNavController.viewControllers.remove(at: index)
                }
            }
        }
        
        let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
        
        if let vc = st.instantiateViewController(withIdentifier: "ThankYouVC") as? ThankYouVC {
            var options = TYOptions()
            
            options.onButtonAction = {
                CommonHandler.shared().currentNavController.popViewController(animated: true)
            }
            
            options.title = message
            options.buttonTitle = "Go to Home"
            options.logoImage = "success_green"
            options.showJourneyHeader = false
            vc.setData(config: options)
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
    }
}

@available(iOS 13.0, *)
extension NFCScannerVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        self.session = NFCTagReaderSession(pollingOption: .iso14443, delegate: self)
        self.session?.alertMessage = "Hold Your Phone to the nearest #Stashtag"
        self.session?.begin()
    }
}

@available(iOS 13.0, *)
extension NFCScannerVC: NFCTagReaderSessionDelegate {
    
    func tagReaderSessionDidBecomeActive(_ session: NFCTagReaderSession) {
        print("Session Begin!")
    }
    
    func tagReaderSession(_ session: NFCTagReaderSession, didInvalidateWithError error: Error) {
        print("Error with Launching Session")
    }
    
    func tagReaderSession(_ session: NFCTagReaderSession, didDetect tags: [NFCTag]) {
        print("Connecting To Tag")
        
        if tags.count > 1 {
            session.alertMessage = "More Than One Tag Detected, Please try again"
            session.invalidate()
            return
        }
        
        let tag = tags.first!
        session.connect(to: tag) { (error) in
            if nil != error {
                session.invalidate(errorMessage: "Connection Failed")
            }
            if case let .miFare(sTag) = tag {
                let UID = sTag.identifier.map{ String(format: "%.2hhx", $0)}.joined()
//                print("UID:", UID)
//                print(sTag.identifier)

                session.alertMessage = "Stashtag Captured"
                session.invalidate()
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                    DispatchQueue.main.async {
                        self.fetchMessage(tagid: "\(UID)".uppercased())
                    }
                }
            }
        }
    }
}

/*
 URL = https://devapi.stashfin.com/v2/api/

 Request Header = ["auth_token": "8ca1f3286b3fe2549c81c7402449f2ca88333dfa7a10a096d030c160571fd0b6", "Accept": "application/json", "version": "v2", "device_version": "225", "device_id": "50645055442324155", "source": "ios", "Content-Type": "application/x-www-form-urlencoded"]

 Request =======>>>> nfc_data=%5B"tag_id"%3A%20"04AC818021190"%2C%20"msg"%3A%20""%5D&mode=nfc_data&nfc_tag=04AC818021190&checksum=38087467f6f5833c01caa7e866f44ad7be788fd9d8ba2eb02ac944792eacc51d
 Response =======>>>> {"status":false,"message":"Invalid Tag"}




 URL = https://devapi.stashfin.com/v2/api/

 Request Header = ["auth_token": "c6dc8836c6d4091205c934fea5260e9159d9af8ead5e29836b41614ce5fe74d0", "device_id": "50645055442324155", "Content-Type": "application/x-www-form-urlencoded", "Accept": "application/json", "device_version": "225", "source": "ios", "version": "v2"]

 Request =======>>>> nfc_tag=04AC8182021190&mode=nfc_data&nfc_data=%5B"tag_id"%3A%20"04AC8182021190"%2C%20"msg"%3A%20""%5D&checksum=44cb6e3b6844995693ac02be33d1e520c2f339d572c2f3c22859c3e612a41f2e
 Response =======>>>> {"status":true,"message":"Data saved successfully","tag_data":"{\"message\": \"Tag 3 Read successful\"}"}
 */
