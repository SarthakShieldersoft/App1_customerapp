//
//  NotificationVC.swift
//  Stashfin
//
//  Created by Mac New on 15/12/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import SwiftFortuneWheel

struct NotificationModel: Codable {
    let body: String?
    let create_date: String?
    let title: String?
    let landing_page: String?
    let web_url: String?
}

class NotificationVC: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var noDataView: UIView!
    @IBOutlet weak var noDataLabel: UILabel!
    @IBOutlet weak var telegramLbl: UILabel!
    @IBOutlet weak var telegramView: UIView!
    
    private var notificationList = [NotificationModel]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
        
        //SA-2466
        telegramView.isHidden = true
        
/*
#if STASHFIN
        if StoredData.shared().loginDataModel?.telegram_registered == false {
            telegramView.isHidden = false
            setUpTelegramView()
        }
        else {
            telegramView.isHidden = true
        }
#elseif SENTINEL
        telegramView.isHidden = false
        setUpTelegramView()
#endif
*/
        
        getNotificationList()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.NOTIFICATIONS.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Notification", showBack: true, showMenu: false, showNotificationIcon: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setUpTelegramView(){
        let telegramCashBack = StoredData.shared().loginDataModel?.telegram_cashback ?? 0
        telegramView.setCornerRadius()
        telegramView.setShadow()
        telegramView.backgroundColor = UIColor(red: 78.0/255.0, green: 172.0/255.0, blue: 211.0/255.0, alpha:1)
        telegramLbl.font = CustomFont.shared().GETFONT_REGULAR(12)
        telegramLbl.textColor = UIColor.white
        telegramLbl.text = "Join us on Telegram to stay updated with latest offers, payment reminders and earn Stashcash worth up to ₹\(telegramCashBack)"
    }
    
    private func setupView() {
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "There's nothing here", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(17)]))
        
        fullAttributedString.append(NSAttributedString(string: "\n\nWe'll inform you when there's something new", attributes:[.font: CustomFont.shared().GETFONT_REGULAR(16)]))
        
        noDataLabel.attributedText = fullAttributedString
    }
    
    private func setupTableViewData() {
        
        tableView.isHidden = notificationList.isEmpty
        noDataView.isHidden = !self.tableView.isHidden
        
        self.tableView.reloadData()
    }
    
    private func getNotificationList() {
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V3_API_URL+"get-notifications", httpMethod: "GET", autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let data = dictionary["results"] as? [[String: Any]] {
                
                CommonUtils.shared().JSONtoModel(jsonObject: data, type: [NotificationModel].self) { data in
                    self.notificationList.append(contentsOf: data)
                }
            }
            
            self.setupTableViewData()
            
        }, failure: { (error, responseObj) in
            
            self.setupTableViewData()
        },
                                  noNetwork: { (error) in })
    }
    
    @IBAction private func didTapOnTelegramButton(sender : UIButton){
        
        if !telegramView.isHidden {
            CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "TelegramRevisedVC", storyboardName: Storyboard.HOME), animated: true)
        }
    }
}

extension NotificationVC: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return notificationList.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let identifier = "NotificationTVCell_\(notificationList[indexPath.row].title ?? "")"
        var cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? NotificationTVCell
        
        if cell == nil {
            tableView.register(UINib(nibName: "NotificationTVCell", bundle: nil), forCellReuseIdentifier: identifier)
            cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? NotificationTVCell
        }
        
        cell!.setProperties(model: notificationList[indexPath.row], delegate: self, index: indexPath.row)
        return cell!
    }
}

extension NotificationVC: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        CommonHandler.shared().handlePushNotificationRedirection(redirectionPage: notificationList[indexPath.row].landing_page, notifiationID: "",
                                                                 notificationUrl: notificationList[indexPath.row].web_url,
                                                                 type: "2")
    }
}

extension NotificationVC: NotificationCellDelegate {
    func reloadCell() {
        self.tableView.reloadData()
    }
}
