//
//  MRStashPointsTableView.swift
//  Stashfin
//
//  Created by Mac New on 03/03/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class MRStashPointsTableView: UIView {
    
    @IBOutlet weak var tableView: UITableView!
    
    private var dataArr = [MyRewardsVC.StashPointsSectionModel]()
    
    func setProperties(array: [MyRewardsVC.StashPointsSectionModel]?) {
        tableView.tableFooterView = UIView()
        tableView.register(UINib(nibName: "TransactionSectionView", bundle: nil), forHeaderFooterViewReuseIdentifier: "TransactionSectionView")
        
        self.dataArr = array ?? []
        reloadData()
    }
    
    func reloadData() {
        tableView.reloadData()
    }
}

extension MRStashPointsTableView: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        
        let headerCell = tableView.dequeueReusableHeaderFooterView(withIdentifier: "TransactionSectionView") as! TransactionSectionView
        
        if !self.dataArr.isEmpty {
            let sectionModel = self.dataArr[section]
            headerCell.setProperties(title: sectionModel.title, bgColor:.clear)
        }
        else {
            headerCell.setProperties(title: "")
        }
        
        return headerCell
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 52
    }
}

extension MRStashPointsTableView: UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return self.dataArr.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if !self.dataArr.isEmpty {
            let sectionModel = self.dataArr[section]
            return sectionModel.list.count
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "StashPointsCell", for: indexPath) as! StashPointsCell
        
        if !self.dataArr.isEmpty {
            let sectionModel = self.dataArr[indexPath.section]
            
            if !sectionModel.list.isEmpty {
                let model = sectionModel.list[indexPath.row]
                
                cell.setProperties(txRef: model.transaction_id, name: model.name, cashback: model.cashback.get(), txnAmount: model.amount.get(), date: model.date, cb_point: model.cb_point.get())
            }
        }
        
        return cell
    }
}
