//
//  FCRRecommendationVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 09/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class FCRRecommendationVC: UIViewController {
    
    @IBOutlet  weak  var tableView : UITableView!
    var model = FCRStatusViewModel()
    var popUpView : FCRPopUpView!
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitailConfigurations()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Recommendation", showBack: true, showMenu: false, showRightMenu: false, showSnoozeOption: false, showNotificationIcon: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func doInitailConfigurations(){
        tableView.tableFooterView = UIView()
        tableView.isHidden = true
        model.setSectionTypeArray()
        model.getFreeCreditReport {[weak self] success in
            if success{
                self?.tableView.isHidden = false
                self?.tableView.reloadData()
            }
        }
    }
}


extension FCRRecommendationVC : UITableViewDataSource , UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        model.getNumberOfSections()
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        model.getNumberOfRows(section: section)
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch model.sectionArray[indexPath.section]{
        case .header :
            let identifier = "HeaderTableViewCell\(indexPath.row)"
            var cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? HeaderTableViewCell
            if cell == nil {
                tableView.register(UINib(nibName: "HeaderTableViewCell", bundle: nil), forCellReuseIdentifier: identifier)
                cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? HeaderTableViewCell
            }
            cell?.configureCell(model : model)
            return cell!
            
        case .title :
            let identifier = "TitleTableViewCell\(indexPath.row)"
            var cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? TitleTableViewCell
            if cell == nil {
                tableView.register(UINib(nibName: "TitleTableViewCell", bundle: nil), forCellReuseIdentifier: identifier)
                cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? TitleTableViewCell
            }
            cell?.configureCell(model : model)
            return cell!
            
        case .checkMark :
            
            let identifier = "CheckMarkTableViewCell\(indexPath.row)"
            var cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? CheckMarkTableViewCell
            if cell == nil {
                tableView.register(UINib(nibName: "CheckMarkTableViewCell", bundle: nil), forCellReuseIdentifier: identifier)
                cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? CheckMarkTableViewCell
                cell?.configureCell(withData: model.fcrStatusStaticModel.checkMarkData[indexPath.row])
            }
            return cell!
            
        case .refund :
            
            let identifier = "TitleTableViewCell\(indexPath.row)"
            var cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? TitleTableViewCell
            if cell == nil {
                tableView.register(UINib(nibName: "TitleTableViewCell", bundle: nil), forCellReuseIdentifier: identifier)
                cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? TitleTableViewCell
            }
            cell?.configureCellForRefund(model: model)
            return cell!
            
        case .applyNow :
            let cell  = tableView.dequeueReusableCell(withIdentifier: "RecommendationButtonTableViewCell", for: indexPath) as! RecommendationButtonTableViewCell
            cell.configureCell(delegate: self)
            return cell
        default :
            return UITableViewCell()
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
}
extension FCRRecommendationVC : RecommendationButtonTableViewCellDelegate {
    func didTapOnApplyButon(tag: Int) {
        if self.popUpView == nil
        {
            self.popUpView = .fromNib()
            self.popUpView.doInitialConfigurations(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.popUpView.configureView(delegate: self)
        }
        self.navigationController?.view.addSubview(popUpView)
        self.popUpView.showPopup()
    }
}


extension FCRRecommendationVC : FCRPopUpViewDelegate {
    func didTapOnApplyButton(tag: Int) {
        popUpView.removeFromSuperview()
        model.CallChangeProductToCreditLineCard { isSuccess in
            
        }
    }
    
    func didTapOnCloseButton(tag: Int) {
        popUpView.removeFromSuperview()
    }
}
