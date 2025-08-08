//
//  ChooseVoucherVC.swift
//  Stashfin
//
//  Created by Mac New on 08/03/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class ChooseVoucherVC: UIViewController {
    
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var pointsBGView: UIView!
    @IBOutlet weak var headerTitleLabel: UILabel!
    @IBOutlet weak var totalPointsLabel: UILabel!
    @IBOutlet weak var filterButton : UIButton!
    @IBOutlet weak var backButton : UIButton!
    @IBOutlet weak var topBarView : UIView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var pointsBGViewHeight: NSLayoutConstraint!
    @IBOutlet weak var headerViewHeight: NSLayoutConstraint!
    @IBOutlet weak var noDataLbl: UILabel!
    private var modelArray = [VoucherModel]()
    private var allVouchersArray = [VoucherModel]()
    private var isRedeemRestricted = false
    
    private let all                   = 0
    private let locked                = 1
    private let unlocked              = 2
    
    private var textPopupView: CustomPopupView!
    private var parentVC: RedeemStashCashVC?
    private var showBack = true

    class VoucherModel: Codable {
        let id: String?
        let name: String?
        let image_path: String?
        let terms_data: String?
        let amount: String?
        var is_lock: Int?
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
        getVouchersDataService()
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func filterButtonAction(sender : UIButton){
        showPopOver(sender: sender)
    }
    
    private func setupView() {
        //        headerView.isHidden = true
        //        pointsBGView.isHidden  = true
        noDataLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        noDataLbl.text = "No Data Found"
        noDataLbl.isHidden = true
        topBarView.backgroundColor = Color.LIGHTER_GRAY
        self.view.backgroundColor = Color.LIGHTER_GRAY
        self.headerView.backgroundColor = Color.DARK_RED
        pointsBGViewHeight.constant = 0
        headerViewHeight.constant = 0
        headerTitleLabel.isHidden = true
        headerTitleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        headerTitleLabel.text = "Choose the Voucher"
        pointsBGView.setCornerRadius(radius: 15)
        setTotalPoints()
        tableView.tableFooterView = UIView()
        self.backButton.isHidden = !self.showBack
    }
    
    func setData(parentVC: RedeemStashCashVC? = nil, showBack: Bool = true) {
        self.parentVC = parentVC
        self.showBack = showBack
    }
    
    private func showPopOver(sender : UIButton){
        
        var  menuOptionArray = [ListModel]()
        menuOptionArray.append(ListModel(title: "All", icon: nil, itemID: all))
        menuOptionArray.append(ListModel(title: "Unlocked", icon: nil, itemID: unlocked))
        menuOptionArray.append(ListModel(title: "Locked", icon: nil, itemID: locked))
        let st = UIStoryboard(name: Storyboard.SIMPLE_LIST, bundle: nil)
        if let vc = st.instantiateViewController(withIdentifier: "SimpleListVC") as? SimpleListVC {
            vc.setData(listArray: menuOptionArray, delegate: self, width: 150)
            if let popoverPresentationController = vc.popoverPresentationController {
                if let vc = CommonHandler.shared().currentNavController.viewControllers.last {
                    vc.resignFirstResponder()
                    vc.view.endEditing(true)
                }
                popoverPresentationController.permittedArrowDirections = .up
                popoverPresentationController.sourceView = sender
                popoverPresentationController.sourceRect = sender.bounds
                popoverPresentationController.delegate = self
                CommonHandler.shared().currentNavController.present(vc, animated: true, completion: nil)
            }
        }
    }
    
    private func setTotalPoints(points: Any? = nil) {
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "Total Reward Points: ", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(18)]))
        
        if let points = points as? Double {
            fullAttributedString.append(NSAttributedString(string: String(format: "%.0f", points), attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(20)]))
        }
        
        totalPointsLabel.attributedText = fullAttributedString
    }
    
    private func showPopUp(){
        let htmlStr = "<html><body><center><strong>Pay your overdue amount to redeem your Stashcash against the vouchers.</strong></center></body></html>"
        
        self.textPopupView = .fromNib()
        self.textPopupView.setProperties(title: "", message: htmlStr, showNextButton: false, enableDismissOnTouch: true)
        
        if let parentVC = self.parentVC {
            self.textPopupView.setLayout(width: parentVC.view.frame.size.width, height: parentVC.view.frame.size.height)
            parentVC.view.addSubview(self.textPopupView)
        }
        else {
            self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.view.addSubview(self.textPopupView)
        }
        
        self.textPopupView.showPopup()
    }
    
    private func getVouchersDataService() {
        let param: [String: Any] = ["mode" : "stVoucherList"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any]
            {
                if let status = dictionary["status"] as? String, status.lowercased() == "success"
                {
                    if let value = dictionary["is_redeem_restricted"] as? Bool {
                        self.isRedeemRestricted = value
                    }
                    
                    self.setTotalPoints(points: dictionary["total_redeem_point"])
                    
                    if let list = dictionary["vouchers"] as? [[String : Any]], !list.isEmpty
                    {
                        CommonUtils.shared().JSONtoModel(jsonObject: list, type: [VoucherModel].self) { data in
                            self.modelArray = data
                            self.allVouchersArray = data
                            
                            for item in self.modelArray {
                                if let lock = item.is_lock, let amountInt = Double(item.amount ?? "0"), let stashCash = Double(StoredData.shared().totalStashCash ?? "0"), lock == 1 && amountInt >= stashCash
                                {
                                    item.is_lock = 0
                                }
                            }
                        }
                    }
                    self.tableView.reloadData()
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            self.noDataLbl.isHidden = !self.modelArray.isEmpty

        }, failure: { (error, responseObj) in
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension ChooseVoucherVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return modelArray.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "ChooseVoucherCell", for: indexPath) as! ChooseVoucherCell
        
        let model = modelArray[indexPath.row]
        cell.setProperties(model: model)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let model = modelArray[indexPath.row]
        
        if model.is_lock == 1 {
            if self.isRedeemRestricted {
                //SA-772 :: if(value is true) and voucher unlock to redeem, then we need to restrict voucher redeem
                self.showPopUp()
            }
            else {
                let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "ApplyVoucherPopUpVC", storyboardName: Storyboard.HOME) as! ApplyVoucherPopUpVC
                vc.view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
                vc.modalPresentationStyle = .overCurrentContext
                vc.setData(model: model)
                CommonHandler.shared().currentNavController.present(vc, animated: true, completion: nil)
            }
        }
    }
}


extension ChooseVoucherVC  : SimpleListVCDelegate {
    func selectedListOption(item: ListModel) {
        
        if item.itemID == all{
            modelArray = allVouchersArray
        }
        else if item.itemID == locked{
            modelArray = allVouchersArray.filter { voucher in
                voucher.is_lock == 0
            }

            noDataLbl.isHidden = !modelArray.isEmpty
        }
        else if item.itemID == unlocked {
            modelArray =  allVouchersArray.filter { voucher in
                voucher.is_lock == 1
            }

            noDataLbl.isHidden = !modelArray.isEmpty
        }
        tableView.reloadData()
    }
}

extension ChooseVoucherVC : UIPopoverPresentationControllerDelegate {
    
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
        return .none
    }
    
    func popoverPresentationControllerShouldDismissPopover(_ popoverPresentationController: UIPopoverPresentationController) -> Bool {
        return true
    }
}
