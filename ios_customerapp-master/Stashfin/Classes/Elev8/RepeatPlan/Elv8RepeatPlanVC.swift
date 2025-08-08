//
//  Elv8RepeatPlanVC.swift
//  Stashfin
//
//  Created by Mac on 21/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class Elv8RepeatPlanVC: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var titleLbl: UILabel!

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
    
    private func setupView() {
        self.view.backgroundColor = Color.LIGHTER_GRAY

        setElv8Plans()
        
        //show higher amount enabled plan name in above red card description.
        let stageName = list.sorted(by: { Double($0.level_info?.offered_amount ?? "0") ?? 0 > Double($1.level_info?.offered_amount ?? "0") ?? 0 }).first(where: { $0.repayment_plan_info != nil })?.level_info?.level_name ?? ""
        let attributedText = NSMutableAttributedString()
        
        attributedText.append(NSMutableAttributedString(string: "Congratulations!", attributes: [.font : CustomFont.shared().GETFONT_SEMI_BOLD(15)]))
        attributedText.append(NSMutableAttributedString(string: "\n\nYou are now a \(stageName) level Stashfin Elv8 member\nYou have unlocked the following steps in the Elev8 ladder", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(12)]))
        
        titleLbl.attributedText = attributedText
        titleLbl.textAlignment = .center
    }
    
    private func setElv8Plans(){
        tableView.register(UINib(nibName: "Elv8CustomCell", bundle: nil), forCellReuseIdentifier: "cell")

        if let unlockedPlans = StoredData.shared().elv8DataModel?.UnlockedElv8Loans
        {
            let plandetails = StoredData.shared().elv8DataModel?.plans_details
            
            for plan in unlockedPlans {
                
                if let mainPlan = plandetails?.filter({ $0.level_info?.id == plan.id }).first {
                    list.append(mainPlan)
                }
                else {
                    list.append(Elv8ModelClasses.Elv8HomeModel.PlansDetails(level_info: Elv8ModelClasses.Elv8HomeModel.PlansDetails.LevelInfo(level_name: plan.name, offered_amount: plan.amount, cashback_offer_amount: nil, id: plan.id, virtual_card_disbursal: nil), repayment_plan_info: nil))
                }
            }
            
            tableView.reloadData()
        }
    }
}

extension Elv8RepeatPlanVC: UITableViewDelegate, UITableViewDataSource {
    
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

extension Elv8RepeatPlanVC: Elv8CustomCellDelegate {
    func didTapOnApplyNow(tagValue: Int) {
        let plan = list[tagValue-10000]

        let st = UIStoryboard(name: Storyboard.ELEV8, bundle: nil)
        if let vc = st.instantiateViewController(withIdentifier: "Elv8ChooseRepaymentPlanVC") as? Elv8ChooseRepaymentPlanVC {
            vc.setData(plan: plan)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }
    }
}
