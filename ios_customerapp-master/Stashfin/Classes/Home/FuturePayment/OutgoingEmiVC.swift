//
//  OutgoingEmiVC.swift
//  Stashfin
//
//  Created by Mac Mini on 07/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class OutgoingTVCell: UITableViewCell {
    @IBOutlet weak var emiTagLabel: UILabel!
    @IBOutlet weak var emiAmountLabel: UILabel!
    @IBOutlet weak var emiRoiLabel: UILabel!
    @IBOutlet weak var emiStartDateLabel: UILabel!
    @IBOutlet weak var loanAmountLabel: UILabel!
    @IBOutlet weak var emiCloseDateLabel: UILabel!
    
    @IBOutlet weak var loanAmountTitleLabel: UILabel!
    @IBOutlet weak var startDateTitleLabel: UILabel!
    @IBOutlet weak var closeDateTitleLabel: UILabel!
    
    func setProperties(data: FuturePaymentModel.Data, cellIndex: Int) {
        
        loanAmountTitleLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        loanAmountTitleLabel.text = "Loan Amount"
        loanAmountTitleLabel.textColor = Color.DARK_RED
        
        startDateTitleLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        startDateTitleLabel.text = "Start Date"
        startDateTitleLabel.textColor = Color.DARK_RED
        
        closeDateTitleLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        closeDateTitleLabel.text = "Close Date"
        closeDateTitleLabel.textColor = Color.DARK_RED
        
        emiTagLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        emiTagLabel.text = "Loan \(cellIndex)"
        
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: "\(CommonUtils.shared().getValidatedString(string: data.inst_amount))".formatCurrency,
                                                          attributes: [ .font: CustomFont.shared().GETFONT_SEMI_BOLD(20)]))
        
        attributedString.append(NSAttributedString(string: "\nEMI Amount",
                                                          attributes:[
                                                            .font: CustomFont.shared().GETFONT_REGULAR(16)]))
        
        loanAmountLabel.attributedText = attributedString
        
        emiRoiLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        emiRoiLabel.text = "ID: \(CommonUtils.shared().getValidatedString(string: data.loan_id))"
        
        emiAmountLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        emiAmountLabel.text = data.approved_amount
        
        emiStartDateLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        emiStartDateLabel.text = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: data.start_date)
        
        emiCloseDateLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        emiCloseDateLabel.text = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: data.close_date)
    }
}

class OutgoingEmiVC: UIViewController {
    
    @IBOutlet weak var outgoingTable: UITableView!
    
    private var dataListArray: [FuturePaymentModel.Data]!
    private var monthName = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    func setData(data: [FuturePaymentModel.Data], month: String) {
        self.dataListArray = Array(data.reversed())
        self.monthName = month
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "\(self.monthName) EMI's", showBack: true, showMenu: false)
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
    }
}

extension OutgoingEmiVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.dataListArray.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "OutgoingTVCell") as! OutgoingTVCell
        let model = dataListArray[indexPath.row]
        cell.setProperties(data: model, cellIndex: (dataListArray.count - indexPath.row))
        return cell
    }
}
