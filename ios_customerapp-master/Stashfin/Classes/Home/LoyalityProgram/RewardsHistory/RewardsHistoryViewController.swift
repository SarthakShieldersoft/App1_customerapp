//
//  RewardsHistoryViewController.swift
//  Stashfin
//
//  Created by Kshitij Negi on 02/08/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class RewardsHistoryViewController: UIViewController {
    
    @IBOutlet weak private var tableView : UITableView!
    @IBOutlet weak private var noDataLabel : UILabel!
    
    var modelArray = [RewardsHistoryDataModel?]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
        callRewardsHistoryService()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "My Rewards", showBack: true, showMenu: false, showRightMenu: true, showSnoozeOption: false, showReferIcon: false, isFromLoyality: true, delegate: self)
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "My Rewards", showBack: true, showRightMenu: true, uppercasedTitle: false , isFromLoyalty : true ,delegate: self)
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
    
    private func doInitialConfigurations(){
        tableView.delegate = self
        tableView.dataSource = self
        tableView.tableFooterView = UIView()
        tableView.isHidden = true
        noDataLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        noDataLabel.text = "No transaction found"
    }
    
    private func callRewardsHistoryService(type : Int = 0){
        tableView.isHidden = true
        Webservices.shared().getRewardsHistoryData(showLoader: true , type: type) { [weak self] parsedResponseArray in
            self?.modelArray = parsedResponseArray
            self?.noDataLabel.isHidden = true
            self?.tableView.isHidden = false
            self?.tableView.reloadData()
        }
    }
}

extension RewardsHistoryViewController : UITableViewDelegate , UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return modelArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let modelItem = modelArray[indexPath.row] else{
           return  UITableViewCell()
        }
        let identifier = "RewardsHistoryTableViewCell\(indexPath.row)"
        var cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? RewardsHistoryTableViewCell
        if cell == nil {
            tableView.register(UINib(nibName: "RewardsHistoryTableViewCell", bundle: nil), forCellReuseIdentifier: identifier)
            cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? RewardsHistoryTableViewCell
            cell?.configureCellWith(title: modelItem.name, subtitle: modelItem.date, value: modelItem.earn_point)
            if (indexPath.row % 2 != 0) {
                cell?.contentView.backgroundColor = Color.LIGHTER_GRAY
            } else {
                cell?.contentView.backgroundColor = UIColor.white
            }
        }
        return cell!
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 135
    }
    
}

extension RewardsHistoryViewController : HeaderHomeViewDelegate {
    func filterAction(listItem: ListModel) {
        callRewardsHistoryService(type: listItem.itemID)
    }
}

extension RewardsHistoryViewController : JourneyHeaderViewDelegate {
    func didTapOnFilterAction(listItem: ListModel) {
        callRewardsHistoryService(type: listItem.itemID)
    }
}
