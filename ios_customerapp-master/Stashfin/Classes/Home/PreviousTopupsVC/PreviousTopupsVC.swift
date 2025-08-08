//
//  PreviousTopupsVC.swift
//  Stashfin
//
//  Created by Mac Mini on 05/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


class PreviousTopupsVC: UIViewController {
    
    private struct AllTransactionsModel: Codable {
        let txRef: String
        let otherPartyName: String
        let amount: String
        let type: String
        let date: String
    }
    
    private struct TxnSectionModel: Codable {
        let title: String
        let list: [AllTransactionsModel]
    }
    
    @IBOutlet weak var transactionTableView: UITableView!
    @IBOutlet weak var noDataLabel: UILabel!

    private var txnsGroupDataArray = [TxnSectionModel]()
    private var txnsRawDataArray = [AllTransactionsModel]()
    private var txnsDBDic = [Int64 : Data]()
    private var pageNumber: Int64 = 1
    private var reachedEndOfItems = false

    
    override func loadView() {
        super.loadView()
        
        fetchAllTxnDetailsFromDB()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
                
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Previous Topups", showBack: true, showMenu: false)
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
        
        let nib = UINib(nibName: "TransactionSectionView", bundle: nil)
        transactionTableView.register(nib, forHeaderFooterViewReuseIdentifier: "TransactionSectionView")
        
        self.transactionTableView.tableFooterView = UIView()
        self.transactionTableView.separatorStyle = .singleLine

        noDataLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        noDataLabel.text = "No Records Found"

        self.checkAndSetTransactionDetail()
    }
    
    private func checkAndSetTransactionDetail() {
        
        if !self.txnsDBDic.isEmpty, let listData = self.txnsDBDic[self.pageNumber]
        {
            CommonUtils.shared().dataToModel(data: listData, type: [AllTransactionsModel].self) { (list) in
                
                let creditList = list.filter({ $0.type.uppercased() == "CREDIT" })
                
                self.txnsRawDataArray.append(contentsOf: creditList)
                self.groupMonthWiseAndReloadTxns(showLoader: true)
            }
        }
        else {
            self.getTransactionDetails(pageNo: self.pageNumber)
        }
    }
    
    private func fetchAllTxnDetailsFromDB() {

        if let custID = StoredData.shared().getCustomerID()
        {
            let predicate = NSPredicate(format: "(\(CDTransactionsAttributes.userID) == %@)", custID)
            let entityName = String(describing: CDTransactions.self)
            
            CoreDataOperations.shared().fetchAllRecords(predicate: predicate, entityName: entityName) { records in
                
                if let records = records, !records.isEmpty
                {
                    for record in records {
                        if let record = record as? CDTransactions {
                            self.txnsDBDic[record.pageNumber] = record.listData as? Data
                        }
                    }
                }
            }
        }
    }
    
    private func saveTxnDataInDB(list: [AllTransactionsModel], pageNo: Int64) {
       
        CommonUtils.shared().modelToData(list) { (data) in
            CoreDataOperations.shared().saveTxnDetailInDB(pageNo: pageNo, listModelObj: data)
        }
    }
    
    private func groupMonthWiseAndReloadTxns(showLoader: Bool = false)
    {
        if !self.txnsRawDataArray.isEmpty {
            Webservices.shared().showLoader(showLoader: showLoader)
            
            self.pageNumber += 1
            
            let monthlyTransactionDic = Dictionary(grouping: self.txnsRawDataArray) { model -> String in
                return CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: model.date, outputFormat: "MMM yyyy")
            }

            self.txnsGroupDataArray = []

            monthlyTransactionDic.keys.forEach { key in

                self.txnsGroupDataArray.append(TxnSectionModel(title: key, list: monthlyTransactionDic[key] ?? []))
            }
            
            self.txnsGroupDataArray.sort( by: { formatter.date(from: $0.title)! > formatter.date(from: $1.title)! })
            
            if showLoader {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    DispatchQueue.main.async {
                        Webservices.shared().hideLoader(hideLoader: true)
                    }
                }
            }
        }
        
        manageNoDataLabel()
    }
    
    private func manageNoDataLabel() {
        
        transactionTableView.isHidden = self.txnsRawDataArray.isEmpty
        noDataLabel.isHidden = !transactionTableView.isHidden
        
        self.transactionTableView.reloadData()
    }
    
    private let formatter : DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "MMM yyyy"
        return df
    }()

    private func getTransactionDetails(pageNo: Int64) {
        
        guard !reachedEndOfItems else {
            return
        }
        
        let param: [String: Any] = ["mode"      : "cardTransactions",
                                    "pageNo"    : "\(pageNo)"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let list = responseObj as? [[String : Any]], !list.isEmpty {
                                
                CommonUtils.shared().JSONtoModel(jsonObject: list, type: [AllTransactionsModel].self) { data in
                    
                    self.saveTxnDataInDB(list: data, pageNo: pageNo)

                    let creditList = data.filter({ $0.type.uppercased() == "CREDIT" })
                    
                    self.txnsRawDataArray.append(contentsOf: creditList)
                    self.groupMonthWiseAndReloadTxns()
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if error?.lowercased() == "no transactions found" {
                self.manageNoDataLabel()
                self.reachedEndOfItems = true
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension PreviousTopupsVC: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerCell = tableView.dequeueReusableHeaderFooterView(withIdentifier: "TransactionSectionView") as! TransactionSectionView
        
        if !self.txnsGroupDataArray.isEmpty {
            let sectionModel = self.txnsGroupDataArray[section]
            headerCell.setProperties(title: sectionModel.title)
        }
        else {
            headerCell.setProperties(title: "")
        }
        
        return headerCell
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 52
    }
}

extension PreviousTopupsVC: UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return self.txnsGroupDataArray.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if !self.txnsGroupDataArray.isEmpty {
            let sectionModel = self.txnsGroupDataArray[section]
            return sectionModel.list.count
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TransactionCell", for: indexPath) as! TransactionCell

        if !self.txnsGroupDataArray.isEmpty {
            let sectionModel = self.txnsGroupDataArray[indexPath.section]
            
            if !sectionModel.list.isEmpty {
                let model = sectionModel.list[indexPath.row]
                
                cell.setProperties(txRef: model.txRef, otherPartyName: model.otherPartyName, amount: model.amount, type: model.type, date: model.date)
            }
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if !self.txnsGroupDataArray.isEmpty {
            let sectionModel = self.txnsGroupDataArray[indexPath.section]
            
            // Check if the last row number is the same as the last current data element
            if indexPath.section == self.txnsGroupDataArray.count-1, indexPath.row == sectionModel.list.count - 1 {
                self.checkAndSetTransactionDetail()
            }
        }
    }
}

/*
 mode=cardTransactions
 
 
 [{"txRef":"501232419","otherPartyName":"M2P Business","amount":"1000.0","place":"","type":"CREDIT","date":"20-Oct-2020 10:17 PM"},{"txRef":"29421916442","otherPartyName":"HARE KRISHNA FU","amount":"35.4","place":"","type":"DEBIT","date":"20-Oct-2020 09:06 PM"},{"txRef":"696359247","otherPartyName":"M2P Business","amount":"30000.0","place":"","type":"CREDIT","date":"19-Oct-2020 05:09 PM"},{"txRef":"29317727375","otherPartyName":"+TEKRAM BUILDING BHAWA UTHWESTDELHDL IND","amount":"9000.0","place":"","type":"DEBIT","date":"19-Oct-2020 05:07 PM"},{"txRef":"29317480267","otherPartyName":"+TEKRAM BUILDING BHAWA UTHWESTDELHDL IND","amount":"10000.0","place":"","type":"DEBIT","date":"19-Oct-2020 05:05 PM"},{"txRef":"29317583250","otherPartyName":"+TEKRAM BUILDING BHAWA UTHWESTDELHDL IND","amount":"1000.0","place":"","type":"DEBIT","date":"19-Oct-2020 05:02 PM"},{"txRef":"579500795","otherPartyName":"M2P Business","amount":"30000.0","place":"","type":"CREDIT","date":"19-Oct-2020 05:01 PM"},{"txRef":"29316476560","otherPartyName":"+TEKRAM BUILDING BHAWA UTHWESTDELHDL IND","amount":"10000.0","place":"","type":"DEBIT","date":"19-Oct-2020 04:50 PM"},{"txRef":"29316649576","otherPartyName":"+TEKRAM BUILDING BHAWA UTHWESTDELHDL IND","amount":"10000.0","place":"","type":"DEBIT","date":"19-Oct-2020 04:49 PM"},{"txRef":"29316555584","otherPartyName":"+TEKRAM BUILDING BHAWA UTHWESTDELHDL IND","amount":"10000.0","place":"","type":"DEBIT","date":"19-Oct-2020 04:48 PM"},{"txRef":"29216682373","otherPartyName":"ROYAL GREEN WINE SHOP  GURGAON       IND","amount":"1300.0","place":"","type":"DEBIT","date":"18-Oct-2020 04:58 PM"},{"txRef":"29216618850","otherPartyName":"ROYAL GREEN WINE SHOP  GURGAON       IND","amount":"2640.0","place":"","type":"DEBIT","date":"18-Oct-2020 04:57 PM"}]
 
 
 */
