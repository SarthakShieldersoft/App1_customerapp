//
//  RequestCardStatementVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 08/09/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class RequestCardStatementVC: UIViewController {
    
    @IBOutlet weak var tableView : UITableView!
    private var enterEmailPopUp: EnterEmailPopUp!
    private var dateSelectionPopUp: DateSelectionPopUp!
    private var selectedLOVObj : DropDown?
    var lastSelectedView : RadioButtonView?
    
    let model = RequestCardViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.CARD_STATEMENT.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Request Statement", showBack: true, showMenu: false, showRightMenu: true, showSnoozeOption: false, showReferIcon: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func doInitialConfigurations(){
        view.backgroundColor = Color.LIGHTER_GRAY
        tableView.backgroundColor = UIColor.clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.tableFooterView = UIView()
    }
    
    private func callGetCardStatement(params:[String:Any]){
        

        Webservices.shared().getCardStatementFromServer(params: params, showLoader: true) {[weak self] url in
            let now = Date()
            let formatter = DateFormatter()
            formatter.timeZone = TimeZone.current
            formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
            let dateString = formatter.string(from: now)
            var fileName = String(("statement_customerId\(dateString).pdf")) as NSString
            if let cid = StoredData.shared().getCustomerID() {
                 fileName = String(("statement_\(cid)\(dateString).pdf")) as NSString
            }
            let documentsUrl:URL =  (FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first as URL?)!
            let destinationFileUrl = documentsUrl.appendingPathComponent("\(fileName)")
            let request = URLRequest(url:url)
            let sessionConfig = URLSessionConfiguration.default
            let session = URLSession(configuration: sessionConfig)

            let downloadTask = session.downloadTask(with: request) { (tempLocalUrl, response, error) in
                self?.model.count += 1
                if let tempLocalUrl = tempLocalUrl, error == nil {
                    // Success
                    if let statusCode = (response as? HTTPURLResponse)?.statusCode {
                        print("Successfully downloaded. Status code: \(statusCode)")
                    }
                    do {
                        try FileManager.default.copyItem(at: tempLocalUrl, to: destinationFileUrl)
                        do {
                            //Show UIActivityViewController to save the downloaded file
                            let contents  = try FileManager.default.contentsOfDirectory(at: documentsUrl, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)
                            for indexx in 0..<contents.count {
                                if contents[indexx].lastPathComponent == destinationFileUrl.lastPathComponent {
                                    let activityViewController = UIActivityViewController(activityItems: [contents[indexx]], applicationActivities: nil)
                                    DispatchQueue.main.async {
                                        self?.present(activityViewController, animated: true, completion: nil)
                                    }
                                }
                            }
                        }
                        catch  (let err){
                            print("error: \(err)")
                            DispatchQueue.main.async {
                                CommonAlert.shared().showAlert(message: "Error while downloading")
                            }
                        }
                    } catch (let err){
                        print("error: \(err)")
                        DispatchQueue.main.async {
                            CommonAlert.shared().showAlert(message: "Error while downloading")
                        }
                    }
                } else {
                    DispatchQueue.main.async {
                        CommonAlert.shared().showAlert(message: "Error while downloading")
                    }
                }
            }
            downloadTask.resume()
        }
    }
}

extension RequestCardStatementVC : UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return  model.getNumberOfSectcion()
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch model.sectionTypeArray[section] {
        case .title:
            return 1
        case .radioButton:
            return 6
        case .hyperLink:
            return 1
        case .LovList:
            return 1
        case .Button:
            return 2
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        switch model.sectionTypeArray[indexPath.section] {
        case .title:
            let identifier = "TitleTableViewCell\(indexPath.row)"
            var cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? TitleTableViewCell
            if cell == nil {
                tableView.register(UINib(nibName: "TitleTableViewCell", bundle: nil), forCellReuseIdentifier: identifier)
                cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? TitleTableViewCell
                cell?.setProperties(titleText: "Select Time Period", font: CustomFont.shared().GETFONT_SEMI_BOLD(20))
                cell?.separator(hide: false)
                cell?.contentView.backgroundColor = Color.LIGHTER_GRAY
            }
            return cell!
            
        case .radioButton:
            let cell  = tableView.dequeueReusableCell(withIdentifier: "RadioButtonTableCell", for: indexPath) as!
                RadioButtonTableCell
            cell.setProperties(title: model.getRadioButtonItem(index: indexPath.row).name , delegate: self)
            cell.separator(hide: false)
            cell.contentView.backgroundColor = Color.LIGHTER_GRAY
            return cell
            
        case .hyperLink :
            let cell  = tableView.dequeueReusableCell(withIdentifier: "HyperLinkTableViewCell", for: indexPath) as! HyperLinkTableViewCell
            cell.setProperties(plainText: "Email ID to receive statement", hyperLinkText: "Other Email ID", delegate: self)
            cell.separator(hide: true)
            return cell
            
        case .LovList :
            let cell = tableView.dequeueReusableCell(withIdentifier: "LovFieldTbCell", for: indexPath) as! LovFieldTbCell
            cell.setProperties(title: "", delegate: self)
            cell.separator(hide: true)
            return cell
            
        case .Button :
            if indexPath.row == 0 {
                let cell = tableView.dequeueReusableCell(withIdentifier: "SendEmailTableViewCell", for: indexPath) as! SendEmailTableViewCell
                cell.configureCell(withTitle: "Send on Email" , delegate: self)
                cell.separator(hide: true)
                return cell
            }
            else if indexPath.row == 1 {
                var cell = tableView.dequeueReusableCell(withIdentifier: "ButtonTbViewCell") as? ButtonTbViewCell
                if cell == nil {
                    tableView.register(UINib(nibName: "ButtonTbViewCell", bundle: nil), forCellReuseIdentifier: "ButtonTbViewCell")
                    cell = tableView.dequeueReusableCell(withIdentifier: "ButtonTbViewCell") as? ButtonTbViewCell
                }
                cell?.separator(hide: true)
                cell?.setProperties(title: "Download PDF", tag: 3333, delegate: self)
                return cell!
            }
            return UITableViewCell()
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        switch model.sectionTypeArray[indexPath.section] {
        case .title:
            return 70
        case .radioButton:
            return 70
        case .hyperLink:
            return 50
        case .LovList:
            return 70
        case .Button:
            return 65
        }
    }
}

extension RequestCardStatementVC : ButtonTbViewCellDelegate {
    func didTapOnButton(tag: Int) {
        guard let period = model.getPeriod() else {
            CommonAlert.shared().showAlert(message: "Please select 1 time period")
            return
        }
        if period.contains("custom") && (dateSelectionPopUp.dateSelectionView1.getFieldValue().isEmpty && dateSelectionPopUp.dateSelectionView2.getFieldValue().isEmpty)  {
            CommonAlert.shared().showAlert(message: "Please select custom duration date")
            return
        }
        var params = [String:Any]()
        params["download_pdf"] = true
        if let period = model.getPeriod(), !period.contains("custom"){
            params["period"] = period
        }else{
            params["from_date"] = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: dateSelectionPopUp.dateSelectionView1.getFieldValue(), outputFormat: Constants.DATE_FORMAT_SERVICE)
            params["to_date"] = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: dateSelectionPopUp.dateSelectionView2.getFieldValue(), outputFormat: Constants.DATE_FORMAT_SERVICE)
        }
        callGetCardStatement(params:params)
    }
}

extension RequestCardStatementVC: RadioButtonTableCellDelegate{
    func didTapOnRadioButton(view: RadioButtonView) {
        
        lastSelectedView?.radioButton.isSelected = false
        lastSelectedView = view
        if !view.radioButton.isSelected {
            view.radioButton.isSelected = true
        }
        if let str = view.titleLabel.text{
            if str.contains("1 Month"){
                model.setPeriod(period: "1m")
            }
            else if str.contains("3"){
                model.setPeriod(period: "3m")
            }
            else if str.contains("6"){
                model.setPeriod(period: "6m")
            }
            else if str.contains("1 year"){
                model.setPeriod(period: "1y")
            }
            else if str.contains("Financial"){
                model.setPeriod(period: "fy")
            }
            else if str.contains("Custom Duration"){
                model.setPeriod(period: "custom")
                self.dateSelectionPopUp = .fromNib()
                self.dateSelectionPopUp.doInitialConfigurations(delegate: self, width: self.view.frame.size.width, height: self.view.frame.size.height)
                self.view.addSubview(self.dateSelectionPopUp)
                self.dateSelectionPopUp.showPopup()
            }
        }
    }
}

extension RequestCardStatementVC : SendEmailTableViewCellDelegate {
    func didTapOnSendMailButton(sender: UIButton) {
        guard let period = model.getPeriod() else {
            CommonAlert.shared().showAlert(message: "Please select 1 time period")
            return
        }
        if period.contains("custom") && (dateSelectionPopUp.dateSelectionView1.getFieldValue().isEmpty && dateSelectionPopUp.dateSelectionView2.getFieldValue().isEmpty)  {
            CommonAlert.shared().showAlert(message: "Please select custom duration date")
            return
        }
        if selectedLOVObj == nil {
            CommonAlert.shared().showAlert(message: "Please select 1 email from dropdown")
            return
        }
        var params = [String:Any]()
        params["download_pdf"] = false
        params["email"] = selectedLOVObj?.name ?? ""
        if let period = model.getPeriod(), !period.contains("custom"){
            params["period"] = period
        }else{
            params["from_date"] = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: dateSelectionPopUp.dateSelectionView1.getFieldValue(), outputFormat: Constants.DATE_FORMAT_SERVICE)
            params["to_date"] = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: dateSelectionPopUp.dateSelectionView2.getFieldValue(), outputFormat: Constants.DATE_FORMAT_SERVICE)
        }
        callGetCardStatement(params: params)
    }
}

extension RequestCardStatementVC : LovFieldTbCellDelegate {
    func selectedLovItem(selectedObj: DropDown, btntag: Int) {
        self.selectedLOVObj = selectedObj
    }
}
extension RequestCardStatementVC : HyperLinkTableViewCellDelegate {
    func didTapOnSelectEmailButton(id: Int) {
        guard let period = model.getPeriod() else {
            CommonAlert.shared().showAlert(message: "Please select 1 time period")
            return
        }
        if period.contains("custom") && (dateSelectionPopUp.dateSelectionView1.getFieldValue().isEmpty && dateSelectionPopUp.dateSelectionView2.getFieldValue().isEmpty)  {
            CommonAlert.shared().showAlert(message: "Please select custom duration date")
            return
        }
        self.enterEmailPopUp = .fromNib()
        self.enterEmailPopUp.doInitialConfigurations(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self, buttonTitle: "Send Statement")
        self.view.addSubview(self.enterEmailPopUp)
        self.enterEmailPopUp.showPopup()
    }
}
extension RequestCardStatementVC : EnterEmailPopUpDelegate {
    
    func didTapOnApplyButton(emailId: String, tag: Int) {
        enterEmailPopUp.removeFromSuperview()
        var params = [String:Any]()
        params["download_pdf"] = false
        params["email"] = emailId
        if let period = model.getPeriod(), !period.contains("custom"){
            params["period"] = period
        }else{
            params["from_date"] = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: dateSelectionPopUp.dateSelectionView1.getFieldValue(), outputFormat: Constants.DATE_FORMAT_SERVICE)
            params["to_date"] = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: dateSelectionPopUp.dateSelectionView2.getFieldValue(), outputFormat: Constants.DATE_FORMAT_SERVICE)
        }
        callGetCardStatement(params: params)
    }
    
    func didTapOnCloseButton() {
        enterEmailPopUp.removeFromSuperview()
    }
}
extension RequestCardStatementVC : DateSelectionPopUpDelegate {
    func isValidDuration(isValid: Bool) {
        if isValid {
            dateSelectionPopUp.removeFromSuperview()
        }
    }
    
    func didTapOnBgButton(tag: Int) {
        dateSelectionPopUp.removeFromSuperview()
    }
}
