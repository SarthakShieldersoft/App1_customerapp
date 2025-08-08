//
//  FCRAnalysisDetailViewController.swift
//  Stashfin
//
//  Created by Kshitij Negi on 11/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class FCRAnalysisDetailViewController: UIViewController {
    
    @IBOutlet  private weak  var tableView : UITableView!
    var model = FCRAnalysisDetailViewModel()
    override func viewDidLoad(){
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    private func doInitialConfigurations(){
        tableView.backgroundColor = Color.LIGHTER_GRAY
        tableView.tableFooterView = UIView()
        tableView.isHidden = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: model.fcrAnalysisModel?.name
                                , showBack: true, showMenu: false, showRightMenu: false, showSnoozeOption: false, showNotificationIcon: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    func userDataWith(userData : FCRAnalysisDetailModel){
        let _ = view
        model.setAnalysisDetailData(userData: userData)
        self.tableView.isHidden = false
        self.tableView.reloadData()
    }
}

extension FCRAnalysisDetailViewController : UITableViewDelegate , UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return model.getNumberOfSection()
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch model.sectionArray[section] {
        case.detail :
            return model.getNumberOfRowsForDetailSection()
        case .tips :
            return model.getNumberOfRowsForTipSection()
        case .cardUtilization:
            return model.getNumberOfRowsForCardsection()
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch model.sectionArray[indexPath.section] {
        case .detail:
            let cell = tableView.dequeueReusableCell(withIdentifier: "FCRAnalysisDetailCell", for: indexPath) as! FCRAnalysisDetailCell
            cell.configureCell(withItem: (model.fcrAnalysisModel?.detail?[indexPath.row])!)
            return cell
        case .tips:
            let cell = tableView.dequeueReusableCell(withIdentifier: "FCRTipsTableViewCell", for: indexPath) as! FCRTipsTableViewCell
            cell.configureCell(withItem: model.fcrAnalysisModel?.tip_message ?? "")
            return cell
        case .cardUtilization:
            let cell = tableView.dequeueReusableCell(withIdentifier: "FCRCardUtilizationCell", for: indexPath) as! FCRCardUtilizationCell
            cell.configureCell(vModel: model)
            cell.containerView.addLineDashedStroke(pattern: [2,2], radius: 10, color: UIColor.black.cgColor)
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}
