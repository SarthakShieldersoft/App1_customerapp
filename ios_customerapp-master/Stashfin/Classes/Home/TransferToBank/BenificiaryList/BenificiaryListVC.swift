//
//  BenificiaryListVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 20/10/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class BenificiaryListVC: UIViewController {
    
    
    @IBOutlet weak var nxtButton : NextButtonView!
    @IBOutlet weak var titlelbl : UILabel!
    @IBOutlet weak var tableView : UITableView!
    var benificiaryArr = [BenificiaryModel]()
    var textPopupView : CustomPopupView!
    var transactionSuccessPopUp : TransactionSuccessPopUp!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
        callServiceGetBenificiaryList()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.PAYEE_LIST_FRAGMENT.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Fund Transfer", showBack: false, showMenu: true, showRightMenu: false, showSnoozeOption: true , showNotificationIcon: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func doInitialConfigurations() {
        titlelbl.textColor = UIColor.darkGray
        titlelbl.font = CustomFont.shared().GETFONT_REGULAR(20)
        nxtButton.setProperties(nextBtnTitle: "Add New Benificiary", delegate: self)
        titlelbl.text = "Add a benificiary to start transferring funds"
        titlelbl.isHidden = true
        tableView.isHidden = true
        tableView.tableFooterView = UIView()
    }
    
    
    private func callServiceGetBenificiaryList(){
        let params : [String : Any] = ["mode" : "getCustomerPayee"]
        Webservices.shared().callGetCustomerPayee(params: params, showLoader: true) {[weak self] parsedJson in
            if parsedJson == nil {
                self?.titlelbl.text = "Add a benificiary to start transferring funds"
                self?.titlelbl.isHidden = false
                self?.tableView.isHidden = true
            }else{
                self?.benificiaryArr = parsedJson!
                self?.tableView.isHidden = false
                self?.tableView.reloadData()
            }
        }
    }
    
    func showPopUp(isSuccess: Bool?, referenceID: String?, name: String?, nameSender: String?, remarks: String?, date: String?, amount: String?) {
        if let _ = isSuccess {
            if isSuccess! {
                self.transactionSuccessPopUp = .fromNib()
                let date = Date()
                let currentDateStr = date.getFormatedDateString(outputFormat: Constants.DATE_FORMAT_VIEW)
                self.transactionSuccessPopUp.doInitialConfigurations(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self)
                self.transactionSuccessPopUp.setData(name: name , nameSender: nameSender, remarks: remarks, date: currentDateStr , amount: amount, referenceId: referenceID)
                self.view.addSubview(self.transactionSuccessPopUp)
            }
            else {
                self.textPopupView = .fromNib()
                self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                self.textPopupView.setProperties(title: "Transaction Failed", message: "" , delegate: self, showCloseButton: true, showHeaderImage: true,headerImage: "errorAlert" ,showNextButton: true, nextButtonTitle: "Try Again", enableNextButton: true, enableDismissOnTouch: true, tag: 1000)
                self.view.addSubview(self.textPopupView)
                self.textPopupView.showPopup()
            }
        } else {
            self.textPopupView = .fromNib()
            self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.textPopupView.setProperties(title: "Processing....", message :  "We are processing your transaction , you will be notified once the funds will be transfered" , delegate: self, showCloseButton: true, showHeaderImage: true, headerImage: "timeSand",showNextButton: true, nextButtonTitle: "Done", enableNextButton: true, enableDismissOnTouch: true, tag: 2000)
            self.view.addSubview(self.textPopupView)
            self.textPopupView.showPopup()
        }
    }
}

extension BenificiaryListVC : UITableViewDelegate , UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return benificiaryArr.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let identifier = "BenificiaryDetailTbCell\(indexPath.row)"
        var cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? BenificiaryDetailTbCell
        if cell == nil {
            tableView.register(UINib(nibName: "BenificiaryDetailTbCell", bundle: nil), forCellReuseIdentifier: identifier)
            cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? BenificiaryDetailTbCell
            cell?.configureCellFor(model: benificiaryArr[indexPath.row])
        }
        return cell!
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let storyBoard : UIStoryboard = UIStoryboard(name: Storyboard.HOME , bundle:nil)
        let vc = storyBoard.instantiateViewController(withIdentifier: "BenificiaryDetailVC") as! BenificiaryDetailVC
        vc.benificiaryData = benificiaryArr[indexPath.row]
        
        let vcNew = CommonUtils.shared().intializeViewController(vcIdentifier: "OtpTransferVC", storyboardName: Storyboard.HOME) as? OtpTransferVC
        vcNew?.delegate = self
        vc.vc = vcNew
        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
    }
}

extension BenificiaryListVC : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "AddBenificiaryVC", storyboardName: Storyboard.HOME)
        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
    }
}

extension BenificiaryListVC : OtpTransferVCDelegate {
    func didreSendOtp() {
        
    }
    
    func didTapOnSendOtp(otp: String) {
        
    }
}

extension BenificiaryListVC : CustomPopupDelegate{
    func actionCallBack(tag: Int) {
        if tag == 1000 {
            textPopupView.removeFromSuperview()
        }
        else if tag == 2000 {
            textPopupView.removeFromSuperview()
        }
        else{
            textPopupView.removeFromSuperview()
        }
    }
}

extension BenificiaryListVC : TransactionSuccessPopUpDelegate{
    func didTapOnCrossButton(tag: Int) {
        transactionSuccessPopUp.removeFromSuperview()
    }
}
