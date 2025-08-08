//
//  DashboardSUVC.swift
//  Stashfin
//
//  Created by Mac on 21/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class DashboardSUVC: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    
    @IBOutlet weak var bg1View: UIView!
    @IBOutlet weak var bg3View: UIView!
    
    @IBOutlet weak var cardDetailLabel: UILabel!
    @IBOutlet weak var billDetailLabel: UILabel!
        
    @IBOutlet weak var cardBgView: UIView!
    @IBOutlet weak var balanceInfoButtonWidth: NSLayoutConstraint!
        
    var cardCarousel: iCarousel!
    
    var carouselModelArray: [String] = []
    
    private let CAROUSEL_SUPPLEMENTARY_CARD = "CAROUSEL_SUPPLEMENTARY_CARD"
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        
        setupView()
        setupCardCarouselData()
        setCardBalanceData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Home")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupCardCarouselData() {
        self.carouselModelArray.removeAll()
           
        self.carouselModelArray.append(CAROUSEL_SUPPLEMENTARY_CARD)

        cardCarousel.reloadData()
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        tableView.register(UINib(nibName: "ButtonCell", bundle: nil), forCellReuseIdentifier: "ButtonCell")
        tableView.tableFooterView = UIView()
               
        cardCarousel = iCarousel()
        cardCarousel.type = .coverFlow
        cardCarousel.backgroundColor = .white
        cardBgView.addSubview(cardCarousel)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) {
            DispatchQueue.main.async {
                self.cardCarousel.frame = CGRect(x: 0, y: 0, width: self.cardBgView.frame.size.width, height: self.cardBgView.frame.size.height)
                self.cardCarousel.dataSource = self
            }
        }
    }
        
    private func setCardValues(bgView: UIView, boldText: String, regularText: String, label: UILabel) {
        bgView.setCornerRadius()
        
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: boldText,
                                                              attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(18)]))
        
        fullAttributedString.append(NSAttributedString(string: regularText,
                                                              attributes:[.font: CustomFont.shared().GETFONT_REGULAR(15)]))
        
        label.textColor = .white
        label.attributedText = fullAttributedString
    }
    
    private func setCardBalanceData() {
        
        self.balanceInfoButtonWidth.constant = 0
        
        if let cardoverview = StoredData.shared().cardDataModel {
            self.setCardValues(bgView: self.bg1View, boldText: "\(StoredData.shared().balanceOnCard ?? 0)".formatCurrency+"\n", regularText: "Available Balance", label: self.cardDetailLabel)

            self.setCardValues(bgView: self.bg3View, boldText: "\(cardoverview.balance_details?.used ?? 0)".formatCurrency+"\n", regularText: "Used Balance", label: self.billDetailLabel)
        }
    }
    
    @IBAction func balanceInfoButtonClicked(_ sender: Any) {
        
    }
}

extension DashboardSUVC : UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "ButtonCell", for: indexPath) as! ButtonCell
        cell.setProperties()
        
        switch indexPath.row {
        case 0:
            cell.button.setImage(UIImage(named: "view_tnx"), for: .normal)
            cell.button.setTitle("View all Transactions", for: .normal)

        case 1:
            cell.button.setImage(UIImage(named: "outgoing_emi"), for: .normal)
            cell.button.setTitle("Previous Topups", for: .normal)
            
        default:
            break
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        switch indexPath.row {
        case 0:
            if StoredData.shared().hasStashFinCard() {
                CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "TransactionsVC", storyboardName: Storyboard.HOME), animated: true)
            }

        case 1:
            if StoredData.shared().hasStashFinCard() {
                CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PreviousTopupsVC", storyboardName: Storyboard.HOME), animated: true)
            }
            
        default:
            break
        }
    }
}

extension DashboardSUVC: iCarouselDataSource {
    
    func numberOfItems(in carousel: iCarousel) -> Int {
        return self.carouselModelArray.count
    }
    
    func carousel(_ carousel: iCarousel, viewForItemAt index: Int, reusing view: UIView?) -> UIView {
        
        switch self.carouselModelArray[index] {
            
        case CAROUSEL_SUPPLEMENTARY_CARD:
            return getRespectiveCardView(model: StoredData.shared().cardDataModel?.cards?.physical)

        default:
            return UIView()
        }
    }

    private func getRespectiveCardView(model: LoanModel.CardModel.Cards.PhysicalVirtualModel?) -> UIView {
        let name = CommonUtils.shared().getValidatedString(string: StoredData.shared().cardDataModel?.card_details?.name).uppercased()
        
        let number = CommonUtils.shared().getValidatedString(string: model?.card_no)
        
        var expiry = ""
        
        if let month = model?.expiry_month, let year = model?.expiry_year {
            expiry = CommonUtils.shared().getValidatedString(string: month) + "/" + CommonUtils.shared().getValidatedString(string: year)
        }
        
        let cvv = CommonUtils.shared().getValidatedString(string: model?.cvv)
        
        let cardView = CustomCardView(frame: cardCarousel.frame)
        cardView.setProperties(name: name, cardNumber: number, expiry: expiry, cvv: cvv, cardType: .Supplementary, showCardBanner: false)
        return cardView
    }
}

extension DashboardSUVC: SupplementaryCardDelegate {
    func supArrowButtonAction(tag: Int) {
        
        
    }
}

