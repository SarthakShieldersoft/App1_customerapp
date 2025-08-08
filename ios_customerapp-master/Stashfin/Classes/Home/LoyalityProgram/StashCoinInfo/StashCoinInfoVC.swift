//
//  StashCoinInfoVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 02/08/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class StashCoinInfoVC: UIViewController {
    
    @IBOutlet private var tableView : UITableView!
    
    var dataModelArray = [KeyValueCellModel]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpModelArray()
        tableView.tableFooterView = UIView()
        tableView.reloadData()
    }
    

    private func getAttributedString(string1 :String , string2 : String, string3 : String)  -> NSMutableAttributedString {
        
        let attributedstring = NSMutableAttributedString()
        
        attributedstring.append(NSAttributedString(string: string1, attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(14)]))
        
        attributedstring.append(NSAttributedString(string: string2, attributes:[.font: CustomFont.shared().GETFONT_BOLD(14)]))
        
        attributedstring.append(NSAttributedString(string: string3, attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(14)]))

        return attributedstring
    }

    private func setUpModelArray() {
        let item1 = KeyValueCellModel(imageName: "referyourfriends",  attributedString: getAttributedString(string1: "Refer your friends and get up to ", string2: "10,000 Stashcash", string3: " every month") )
        
        //SA-1589
//        let item2 = KeyValueCellModel(imageName: "welcomereward", attributedString: getAttributedString(string1: "Get Welcome Rewards of up to ", string2: "1500\nStashcash" , string3: ""))

        let item3 = KeyValueCellModel(imageName: "payemis", attributedString: getAttributedString(string1: "Pay your EMIs on time and get up to ", string2: "1500\nStashcash", string3: ""))
        
//        let item4 = KeyValueCellModel(imageName: "transactonline", attributedString: getAttributedString(string1: "Transact online or swipe at any POS\nterminal to get ", string2: "1% cashback", string3: ""))
        
        let item5 = KeyValueCellModel(imageName: "spinwheel", attributedString: getAttributedString(string1: "Spin the Wheel and get up to ", string2: "300\nStashcash", string3: ""))

        
        dataModelArray.append(item1)
//        dataModelArray.append(item2)
        dataModelArray.append(item3)
//        dataModelArray.append(item4)
        dataModelArray.append(item5)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith( showBack: true, showMenu: false, showRightMenu: true, showSnoozeOption: false, showNotificationIcon: false)
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showBack: true, isTransparentHeader: true, uppercasedTitle: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
        if let header = CommonHandler.shared().journeyHeaderView{
            header.isHidden = true
        }
    }
    
    func makeAttributedString(firstString : String , secondString : String) -> NSMutableAttributedString {
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: firstString, attributes: [.font: CustomFont.shared().GETFONT_BOLD(25)]))
        fullAttributedString.append(NSAttributedString(string: secondString, attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(16)]))
        return fullAttributedString
    }
}

extension StashCoinInfoVC : UITableViewDelegate , UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        4
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return 1
        }
        else if section == 1 {
            return 1
        }
        else if section == 2 {
            return dataModelArray.count
        }
        else if section == 3 {
            return 1
        }else{
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if indexPath.section == 0 {
            let identifier = "HeaderTableViewCell\(indexPath.row)"
            var cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? HeaderTableViewCell
            if cell == nil {
                tableView.register(UINib(nibName: "HeaderTableViewCell", bundle: nil), forCellReuseIdentifier: identifier)
                cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? HeaderTableViewCell
                cell?.setProperties(imgname: "GiftCard", textString: nil, attributedTextString: makeAttributedString(firstString: "Congratulations!\n\n", secondString: "You are now a part of Stashfin Rewards\n Club\n\nEarn Stashcash to get vouchers from top brands or get discounts on your EMIs."))
            }
            return cell!
        }
        else if indexPath.section  == 1 {
            let identifier = "TitleTableViewCell\(indexPath.row)"
            var cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? TitleTableViewCell
            if cell == nil {
                tableView.register(UINib(nibName: "TitleTableViewCell", bundle: nil), forCellReuseIdentifier: identifier)
                cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? TitleTableViewCell
                cell?.setProperties(titleText: "Start earning your Stashcash today!", font: CustomFont.shared().GETFONT_BOLD(18))
            }
            return cell!
        }
        else if indexPath.section  == 2 {
            let cell  = tableView.dequeueReusableCell(withIdentifier: "MyReferralsDetailTableViewCell", for: indexPath) as! MyReferralsDetailTableViewCell
            cell.setData(item: dataModelArray[indexPath.row])
            
            return cell
        }
        else if indexPath.section == 3 {
            let cell  = tableView.dequeueReusableCell(withIdentifier: "ButtonTableViewCell", for: indexPath) as! ButtonTableViewCell
            cell.delegate = self
            cell.configureCell(buttonTitle: "Know More")
            return cell
            
        }
        else{
            return UITableViewCell()
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}

extension StashCoinInfoVC : ButtonTableViewCellDelegate {
    func didTapOnAppyNowButton(tag: Int) {
        let token = CommonUtils.shared().getValidatedString(string: CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.AUTH_TOKEN))
        let deviceId = CommonUtils.shared().getValidatedString(string:CommonUtils.shared().getDeviceID())

        let vc = WebPageVC()
        vc.setData(url: ServiceUrl.MAIN_WEB_URL + "customer-service/stashcash-loyalty-program?" + "auth_token=" + token + "&device_id=" + deviceId, urlType: .WEB_LINK)
        CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
    }
}
