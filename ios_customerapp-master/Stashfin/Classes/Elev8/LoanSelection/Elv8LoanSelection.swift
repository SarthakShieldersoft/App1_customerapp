//
//  Elv8LoanSelection.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 27/10/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit


class Elv8LoanSelection : UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var subTitleLbl: UILabel!
    @IBOutlet weak var topImg: UIImageView!
    @IBOutlet weak var bottomLbl: UILabel!
    
    private var list = [Elv8ModelClasses.Elv8HomeModel.PlansDetails]()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Choose Loan Amount")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
                
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setTopView(){
        
        var topImageName = "bronze_dashboard"
        var stageName = "Bronze"
        
        if !list.isEmpty {
            if let levelName = list[0].level_info?.level_name {
                stageName = levelName
                topImageName = "\(CommonHandler.shared().getIconName(labelName: stageName))_dashboard"
            }
        }
        
        topImg.image = UIImage(named: topImageName)
        
        
        let attributedText = NSMutableAttributedString()
        
        attributedText.append(NSMutableAttributedString(string: "You are now a ", attributes: [.font : CustomFont.shared().GETFONT_SEMI_BOLD(15)]))
        attributedText.append(NSMutableAttributedString(string: stageName, attributes: [.font : CustomFont.shared().GETFONT_SEMI_BOLD(15), .foregroundColor: Color.DARK_BLUE]))
        attributedText.append(NSMutableAttributedString(string: " level Stashfin Elev8 member\n\n", attributes: [.font : CustomFont.shared().GETFONT_SEMI_BOLD(15)]))
        attributedText.append(NSMutableAttributedString(string: "You have unlocked the following steps in the Elev8 ladder", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(13)]))
        
        subTitleLbl.attributedText = attributedText
        subTitleLbl.textAlignment = .center
    }
    
    private func setupView() {
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        setElv8Plans()

        setTopView()

        titleLbl.text = "Congratulations!"
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(21)
        titleLbl.textAlignment = .center
                
        bottomLbl.text = "Choose the loan amount that you need"
        bottomLbl.textAlignment = .center
        bottomLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(13)
    }
    
    private func setElv8Plans(){
        
        tableView.register(UINib(nibName: "Elv8CustomCell", bundle: nil), forCellReuseIdentifier: "cell")

        if let plandetails = StoredData.shared().elv8DataModel?.plans_details {
            
            list.append(contentsOf: plandetails)
            list = list.reversed()
            tableView.reloadData()
        }
    }
}

extension Elv8LoanSelection: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return list.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! Elv8CustomCell
        let plan = list[indexPath.row]
        cell.setProperties(plan: plan, iconName: CommonHandler.shared().getIconName(labelName: plan.level_info?.level_name), delegate: self, tag: 10000+indexPath.row)

        return cell
    }
}

extension Elv8LoanSelection: Elv8CustomCellDelegate {
    func didTapOnApplyNow(tagValue: Int) {
        let plan = list[tagValue-10000]

        let st = UIStoryboard(name: Storyboard.ELEV8, bundle: nil)
        if let vc = st.instantiateViewController(withIdentifier: "Elv8ChooseRepaymentPlanVC") as? Elv8ChooseRepaymentPlanVC {
            vc.setData(plan: plan)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }
    }
}
