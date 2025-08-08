//
//  DocumentViewerVC.swift
//  Stashfin
//
//  Created by Mac on 14/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import WebKit

class DocumentViewerVC: UIViewController {
    
    @IBOutlet weak var webView: WKWebView!
    
    private var url: URL!
    private var headerTitle: String!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        self.webView.load(URLRequest(url: self.url))
    }
    
    func setData(url: String, title: String) {
        self.url = URL(string: url)
        self.headerTitle = title
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: self.headerTitle, showBack: true, showMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
}
