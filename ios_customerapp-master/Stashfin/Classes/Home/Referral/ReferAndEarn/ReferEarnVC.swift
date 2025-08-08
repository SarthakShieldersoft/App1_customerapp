//
//  ReferEarnVC.swift
//  Stashfin
//
//  Created by Mac New on 25/02/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation
import Firebase


class ReferEarnVC: UIViewController {

    @IBOutlet weak var track1View: TrackView!
    @IBOutlet weak var track2View: TrackView!
    @IBOutlet weak var staticLbl1: UILabel!

    @IBOutlet weak var myRewardsButton: NextButtonView!
    @IBOutlet weak var shareButton: NextButtonView!
    @IBOutlet weak var shareCodeStaticLabel: UILabel!
    @IBOutlet weak var codeLabel: UILabel!
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var dashedBorderView: UIView!
    var referCode : String?
    private var referModelResponse: ReferModel?
    private var sharableShortLink = ""
    

    private struct ReferModel: Codable {
        let refer_eligible: Bool?
        let refer_code: String?
        let msg: String?
        let refer_url: String?
        let firebase_url: String?
        let redirect_url: String?
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        getReferalDetailService()
        setupView()
        dashedBorderView.addDashedBorder(fillcolor: Color.LIGHTER_GRAY.cgColor, strokeColor: UIColor.black.cgColor)
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        containerView.round(corners: [.topLeft,.topRight], cornerRadius: 30)
    }
    
    private func setupView() {
        self.view.backgroundColor = Color.LIGHTER_GRAY
        staticLbl1.text = "Refer your friends!"
        staticLbl1.font = CustomFont.shared().GETFONT_BOLD(20)

        shareButton.setProperties(nextBtnTitle: "Share Now", delegate: self, tag: 1002)
        
        let attributedstring = NSMutableAttributedString(string: "Refer your friends and get up to ", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(14)])
        attributedstring.append(NSAttributedString(string: "10,000 Stashcash", attributes: [.font: CustomFont.shared().GETFONT_BOLD(14)]))
        attributedstring.append(NSAttributedString(string: " every month", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(14)]))
        track1View.setProperties(text: (attributedstring as NSAttributedString), iconImage: "refermoney", lineColor: Color.DARK_RED)
        track2View.setProperties(text: NSAttributedString(string: "Invite 1 or more friends by sharing your unique Referral Code.", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(14)]), iconImage: "referpeople", lineColor: Color.DARK_RED)
        shareCodeStaticLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        shareCodeStaticLabel.text = "Share your Referral Code Now!"
        codeLabel.text = referCode
        codeLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(25)
        codeLabel.textAlignment = .center
        self.view.layoutIfNeeded()
    }
    
    private func getTrackText(line1: String, line2: String) -> NSAttributedString {
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: line1, attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(18)]))
        
        if !line2.isEmpty {
            fullAttributedString.append(NSAttributedString(string: "\n\(line2)", attributes:[.font: CustomFont.shared().GETFONT_REGULAR(15)]))
        }
        
        return fullAttributedString
    }
        
    @IBAction func copyButtonClicked(_ sender: Any) {

        if let msg = self.referModelResponse?.msg {
            UIPasteboard.general.string = "\(msg) \(self.sharableShortLink)"

            ToastBannerUtils.shared().showBanner(msg: "Code Copied", duration: 2.0)
        }
    }
    
    @IBAction func cancelButtonAction(_ sender : Any){
        self.dismiss(animated: true, completion: nil)
    }
    
    private func getReferalDetailService() {
        let param: [String: Any] = ["mode" : "refer_eligible"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: false, success: { (header, responseObj) in
           
            if let dictionary = responseObj as? [String : Any]
            {
                if let status = dictionary["status"] as? Bool, status == true
                {
                    CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: ReferModel.self) { data in
                        self.referModelResponse = data
                        
                        if let code = self.referCode {
//                            self.codeLabel.text = code
//                            self.viewWillLayoutSubviews()
//                            self.codeLabel.addDashedBorder()

                            if let dynamicLinksDomainURIPrefix = self.referModelResponse?.firebase_url, let referUrl = self.referModelResponse?.refer_url, let link = URL(string: referUrl+"?utm_source=\(code)")
                            {
                                if let linkBuilder = DynamicLinkComponents(link: link, domainURIPrefix: String(dynamicLinksDomainURIPrefix.dropLast()))
                                {
                                    linkBuilder.iOSParameters = DynamicLinkIOSParameters(bundleID: CommonUtils.shared().getValidatedString(string: Bundle.main.bundleIdentifier))
                                    linkBuilder.iOSParameters?.appStoreID = "1276990457"
                                    linkBuilder.androidParameters = DynamicLinkAndroidParameters(packageName: "com.stashfin.android")
                                    
//                                    if let longDynamicLink = linkBuilder.url {
//                                        print("The long URL is: \(longDynamicLink.absoluteString.removingPercentEncoding ?? "")")
//                                        //https://stash.page.link/?link=https://st-f.in/ref/?utm_source=ZAABACHD&apn=com.stashfin.android&ibn=com.Stashfin.iOS
//                                    }
                                    
                                    linkBuilder.shorten() { url, warnings, error in
                                        if let url = url?.absoluteString {
                                            self.sharableShortLink = url.replacingOccurrences(of: dynamicLinksDomainURIPrefix, with: referUrl)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }

        }, failure: { (error, responseObj) in
            
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension ReferEarnVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if tag == 1001 {
            //My Rewards
            
            if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC, let index = menuVC.getMenuIndex(menuID: menuVC.MENU_MY_REWARDS) {
                menuVC.tableCellTapAction(index: index)
            }
            else {
                CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "MyRewardsVC", storyboardName: Storyboard.HOME), animated: true)
            }
        }
        else if tag == 1002 {
            //Share
            
            if let msg = self.referModelResponse?.msg {
                let items: [Any] = ["\(msg) \(self.sharableShortLink)"]
                let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
                controller.modalPresentationStyle = .popover
                
                if UI_USER_INTERFACE_IDIOM() == .pad {
                    if let wPPC = controller.popoverPresentationController {
                        wPPC.sourceView = self.view
                        wPPC.sourceRect = CGRect(x: self.view.frame.size.width/2, y: self.view.frame.size.height, width: 0, height: 0);
                        wPPC.permittedArrowDirections = .any
                    }
                }
                
                present(controller, animated: true)
            }
        }
    }
}
