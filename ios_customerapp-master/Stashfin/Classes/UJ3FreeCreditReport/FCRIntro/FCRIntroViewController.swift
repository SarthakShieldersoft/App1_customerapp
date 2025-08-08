//
//  FCRIntroViewController.swift
//  Stashfin
//
//  Created by Kshitij Negi on 05/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class FCRIntroViewController: UIViewController {
    
    @IBOutlet fileprivate weak var tableView: UITableView!
    
    let model = FCRIntroViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    func doInitialConfigurations(){
        tableView.tableFooterView = UIView()
        model.saveData()
    }
}

extension FCRIntroViewController : UITableViewDelegate , UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        model.getNumberOfSections()
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return model.getNumberOfRows(section: section)
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        switch model.sectionArray[indexPath.section] {
        case .header:
            
            let cell  = tableView.dequeueReusableCell(withIdentifier: "FCRIntroTableViewCell", for: indexPath) as! FCRIntroTableViewCell
            cell.setProperties(dataModel: model.fcrIntroModel)
            return cell
            
        case .detail :
            
            let cell  = tableView.dequeueReusableCell(withIdentifier: "FCRDetailTableViewCell", for: indexPath) as! FCRDetailTableViewCell
            cell.setProperties(dataModel: model.fcrIntroModel.fcrDetail[indexPath.row])
            return cell
            
        case .button:
            let cell  = tableView.dequeueReusableCell(withIdentifier: "NextButtonTableViewCell", for: indexPath) as! NextButtonTableViewCell
            cell.setProperties(delegate: self)
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}

extension FCRIntroViewController : NextButtonTableViewCellDelegate {
    func didTapOnContinueButton(tag: Int) {
        model.pushViewController()
    }
}
