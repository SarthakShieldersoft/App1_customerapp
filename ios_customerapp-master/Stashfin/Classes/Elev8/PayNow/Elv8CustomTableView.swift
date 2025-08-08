//
//  Elv8CustomTableView.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 14/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

class Elv8CustomTableView : UIView {
    
    @IBOutlet var containerVw: UIView!
    @IBOutlet weak var tableView: UITableView!
    
    private var list = [Elv8ModelClasses.Elv8HomeModel.UnlockedElv8Loan]()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("Elv8CustomTableView", owner: self, options: nil)
        containerVw.fixInView(self)
        self.layer.masksToBounds = true
    }
    
    func setupList(){
        let nib = UINib(nibName: "Elv8CustomTableViewCell", bundle: nil)
        tableView.register(nib, forCellReuseIdentifier: "customcell")
        
        if let data = StoredData.shared().elv8DataModel {
            if let plans = data.UnlockedElv8Loans {
                list.append(contentsOf: plans)
            }
        }
        
        tableView.reloadData()
    }
}


extension Elv8CustomTableView: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return list.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "customcell", for: indexPath) as! Elv8CustomTableViewCell
        cell.setProperties(model: list[indexPath.row])
        return cell
    }
}
