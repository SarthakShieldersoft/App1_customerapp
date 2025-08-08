//
//  BankStatementUploadVC.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//


import UIKit
import WebKit

class BankStatementUploadVC: UIViewController {
    
    private var webView : WKWebView!
    private var popupWebView: WKWebView?
    
    @IBOutlet weak var reloadButton: UIButton!
    @IBOutlet weak var webContentView: UIView!
    @IBOutlet weak var skipButton: NextButtonView!

    private var loadURL: String!
    private var textPopupView : CustomPopupView!

    override func viewDidLoad() {
        super.viewDidLoad()
                
        let token = CommonUtils.shared().getValidatedString(string: CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.AUTH_TOKEN))
        
        self.loadURL = ServiceUrl.BASE_ROUTE_V2_API_URL + "siteBankStatement?auth_token=\(token)&device_id=\(CommonUtils.shared().getDeviceID())&mode=app" 

        //Use below script to fit content into screen
        let jscript = "var meta = document.createElement('meta'); meta.setAttribute('name', 'viewport'); meta.setAttribute('content', 'width=device-width'); document.getElementsByTagName('head')[0].appendChild(meta);"
        let userScript = WKUserScript(source: jscript, injectionTime: .atDocumentEnd, forMainFrameOnly: true)

        let wkUController = WKUserContentController()
        wkUController.addUserScript(userScript)

        let preferences = WKPreferences()
        preferences.javaScriptEnabled = true
        preferences.javaScriptCanOpenWindowsAutomatically = true
        
        let configuration = WKWebViewConfiguration()
        configuration.preferences = preferences
        configuration.userContentController = wkUController

        self.webView = WKWebView(frame: self.webContentView.bounds, configuration: configuration)
        self.webView.navigationDelegate = self
        self.webView.uiDelegate = self
        self.webContentView.addSubview(self.webView)
        
        self.loadWebPage()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            DispatchQueue.main.async {
                self.webView.frame = self.webContentView.bounds
            }
        }
        
        skipButton.setProperties(nextBtnTitle: "My bank is not listed", delegate: self)
        
        reloadButton.setTitle("Tap here to reload page", for: .normal)
        reloadButton.setTitleColor(UIColor.gray, for: .normal)
        reloadButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(20)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showRightMenu: true, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func loadWebPage() {
        let urls = NSURL(string: self.loadURL)
        let request = NSURLRequest(url: urls! as URL)
        webView.load(request as URLRequest)
    }
    
    @IBAction func reloadButtonAction(_ sender: Any) {
        loadWebPage()
    }
}

extension BankStatementUploadVC : CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        
        if tag == 5001 {
            Webservices.shared().callBankStatementSkipService()
        }
    }
}

extension BankStatementUploadVC: WKUIDelegate {
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        popupWebView = WKWebView(frame: view.bounds, configuration: configuration)
        popupWebView!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        popupWebView!.navigationDelegate = self
        popupWebView!.uiDelegate = self
        view.addSubview(popupWebView!)
        return popupWebView!
    }
    
    func webViewDidClose(_ webView: WKWebView) {
        if webView == popupWebView {
            popupWebView?.removeFromSuperview()
            popupWebView = nil
        }
    }
}

extension BankStatementUploadVC: WKNavigationDelegate{
    
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        print(error)
        UIApplication.shared.isNetworkActivityIndicatorVisible = false
    }
    
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        UIApplication.shared.isNetworkActivityIndicatorVisible = true
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        UIApplication.shared.isNetworkActivityIndicatorVisible = false
        
        if let url = webView.url?.absoluteString{
            if url.lowercased().contains("login") || url.lowercased().contains("returntoapp") {
                if let vc = CommonUtils.shared().getSpecificVC(targetClass: BankStatementVC.self, navController: CommonHandler.shared().currentNavController) as? BankStatementVC {
                    
                    //success=1 for success
                    if url.lowercased().contains("success=1") {
                        vc.checkBankStatus()
                    }
                    
                    CommonHandler.shared().currentNavController.popToViewController(vc, animated: true)
                }
            }
        }
    }
}

extension BankStatementUploadVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        self.textPopupView = .fromNib()
        self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        self.textPopupView.setProperties(title: "Online Banking is Mandatory!", message: "Banking verification is an important part of our process to ensure you get the best offer in terms of amount & rates. We may not be able to get you approved without this step." , delegate: self, showHeaderImage: true, headerImage: "eNachIcon", nextButtonTitle: "Continue", showCancelButton: true, cancelButtonTitle: "I will do it later", tag: 5000)
        self.textPopupView.setAlignmentForMessageText(alignment: .center)
        self.textPopupView.setRoundCornersForHeaderImage()
        self.view.addSubview(self.textPopupView)
        self.textPopupView.showPopup()
    }
}
