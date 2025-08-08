//
//  FCRAnalysisViewController.swift
//  Stashfin
//
//  Created by Kshitij Negi on 10/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class FCRAnalysisViewController: UIViewController {
    
    @IBOutlet  fileprivate weak var tableView : UITableView!
    
    let model = FCRAnalysisViewModel()
    var previousSelectedCell : FCRAnalysisTableViewCell?
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    private func doInitialConfigurations(){
        tableView.backgroundColor = Color.LIGHTER_GRAY
        tableView.tableFooterView = UIView()
        model.getAnalysisData { [weak self] isSuccess in
            if isSuccess {
                self?.tableView.reloadData()
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Analysis", showBack: true, showMenu: false, showRightMenu: false, showSnoozeOption: false, showNotificationIcon: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
}

extension FCRAnalysisViewController : UITableViewDelegate , UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return model.getNumberOfRows()
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "FCRAnalysisTableViewCell", for: indexPath) as! FCRAnalysisTableViewCell
        cell.configureCell(vModel: model, index: indexPath.row)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if previousSelectedCell != nil {
            previousSelectedCell?.containerView.layer.borderWidth = 0
            previousSelectedCell = tableView.cellForRow(at: indexPath) as? FCRAnalysisTableViewCell
            previousSelectedCell?.containerView.addViewBorder(borderColor: Color.DARK_RED.cgColor, borderWith: 1.0, borderCornerRadius: 10)

        }else{
            previousSelectedCell = tableView.cellForRow(at: indexPath) as? FCRAnalysisTableViewCell
            previousSelectedCell?.containerView.addViewBorder(borderColor: Color.DARK_RED.cgColor, borderWith: 1.0, borderCornerRadius: 10)
        }
        
        model.didSelectCellForRow(index: indexPath.row)
    }
}

