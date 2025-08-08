//
//  FCRStatusViewController.swift
//  Stashfin
//
//  Created by Kshitij Negi on 07/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class FCRStatusViewController: UIViewController{
    
    @IBOutlet weak var tableView : UITableView!
    
    var popUpView : FCRPopUpView!
    
    let model = FCRStatusViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitailConfigurations()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.FRC_DASHBOARD.rawValue
        
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: model.getTitleTextForHeader(), showBack: false, showMenu: true, showRightMenu: true, showSnoozeOption: false, showReferIcon: true)
            model.setSectionTypeArrayForFCR()
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
//        if let header = CommonHandler.shared().headerHomeView {
//            header.isHidden = true
//        }
    }
    
    private func doInitailConfigurations(){
        navigationController?.navigationBar.isHidden = true
        tableView.isHidden = true
        tableView.tableFooterView = UIView()
        model.getFreeCreditReport { [weak self] isSuccess in
            if isSuccess {
                self?.tableView.isHidden = false
                self?.tableView.reloadData()
            }
        }
    }
}

extension FCRStatusViewController : UITableViewDataSource , UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        model.getNumberOfSections()
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        model.getNumberOfRows(section: section)
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch model.sectionArray[indexPath.section]{
        
        case .status:
            if model.fcrStatusModel?.score_value != nil {
                let cell  = tableView.dequeueReusableCell(withIdentifier: "FCRValueTableViewCell", for: indexPath) as! FCRValueTableViewCell
                cell.configureCell(model: model, delegate: self)
                return cell
            }else{
                let cell  = tableView.dequeueReusableCell(withIdentifier: "FCRStatusTableViewCell", for: indexPath) as! FCRStatusTableViewCell
                cell.configureCell(model: model)
                return cell
            }
            
        case .recommendation :
            let identifier = "RecommedationTableViewCell\(indexPath.row)"
            var cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? RecommedationTableViewCell
            if cell == nil {
                tableView.register(UINib(nibName: "RecommedationTableViewCell", bundle: nil), forCellReuseIdentifier: identifier)
                cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? RecommedationTableViewCell
                cell?.configureCell()
            }
            return cell!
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
            let cell  = tableView.dequeueReusableCell(withIdentifier: "ButtonTableViewCell", for: indexPath) as! ButtonTableViewCell
            cell.delegate = self
            cell.configureCell(buttonTitle: "Apply Now")
            return cell
        case .needSomeHelp :
            let identifier = "NeedHelpButtonTableViewCell\(indexPath.row)"
            var cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? NeedHelpButtonTableViewCell
            if cell == nil {
                tableView.register(UINib(nibName: "NeedHelpButtonTableViewCell", bundle: nil), forCellReuseIdentifier: identifier)
                cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? NeedHelpButtonTableViewCell
            }
            cell?.configureCell(pageName: .fcr_recommendation)
            return cell!
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        switch model.sectionArray[indexPath.section]{
        
        case.recommendation :
            model.didTapOnRecommendationView()
        default :
            return
        }
    }
}


extension FCRStatusViewController : ButtonTableViewCellDelegate{
    func didTapOnAppyNowButton(tag: Int) {
        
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


extension FCRStatusViewController : FCRPopUpViewDelegate{
    func didTapOnApplyButton(tag: Int) {
        popUpView.removeFromSuperview()
        model.CallChangeProductToCreditLineCard { isSuccess in
            
        }
    }
    
    func didTapOnCloseButton(tag: Int) {
        popUpView.removeFromSuperview()
    }
}

extension FCRStatusViewController : FCRValueTableViewCellDelegate {
    
    func didTapOnAnalysisButton(tag: Int) {
        model.didTapOnAnalysisButton(tag: tag)
    }
}
