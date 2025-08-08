//
//  TransactionsVC.swift
//  Stashfin
//
//  Created by Mac Mini on 05/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


struct SpendingModel: Hashable {
    let category: String
    let txn_counts: String
    let amount: String
    
    static func ==(left:SpendingModel, right:SpendingModel) -> Bool {
        return left.category == right.category && left.txn_counts == right.txn_counts && left.amount == right.amount
    }
}

class TransactionsVC: UIViewController {
    
    private struct AllTransactionsModel: Codable {
        let txRef: String?
        let otherPartyName: String?
        let amount: String?
        let type: String?
        let date: String?
        let description : String?
    }
    
    private struct CardAnalysisModel: Codable {
        let total_spent: Double
        let spendings: [Spending]
        
        struct Spending: Codable {
            let category: String
            let txn_counts: String
            let amount: String
        }
    }
    
    private struct TxnSectionModel: Codable {
        let title: String
        let list: [AllTransactionsModel]
    }
    
    private struct AnalysisSectionModel: Hashable {
        let title: String
        let catImageName: String
        let parentLineColor: UIColor
        let childLineColor: UIColor
        let list: [SpendingModel]
    }
    
    @IBOutlet weak var transactionButton: UIButton!
    @IBOutlet weak var analysisButton: UIButton!
    @IBOutlet weak var transactionTableView: UITableView!
    @IBOutlet weak var sliderLabel: UILabel!
    @IBOutlet weak var sliderLabelXConstraint: NSLayoutConstraint!
    @IBOutlet weak var tableTopConstraint: NSLayoutConstraint!
    @IBOutlet weak var noDataLabel: UILabel!
    @IBOutlet weak var topWhiteBG: UIView!

    private var txnsGroupDataArray = [TxnSectionModel]()
    private var txnsRawDataArray = [AllTransactionsModel]()
    private var txnsDBDic = [Int64 : Data]()
    private var analysisSectionArray = [AnalysisSectionModel]()
    private var tableYCordOriginal: CGFloat = 0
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
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.ALL_TRANSACTION.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            if CommonHandler.shared().currentNavController.viewControllers.count == 1 {
                //If count == 1, means user is coming from Menu
                header.setTitleWith(line1: "Transaction", showBack: false, showMenu: true)
            }
            else {
                header.setTitleWith(line1: "Transaction", showBack: true, showMenu: false)
            }
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        
        topWhiteBG.isHidden = true

        self.view.backgroundColor = Color.LIGHTER_GRAY
        self.tableYCordOriginal = tableTopConstraint.constant
        
        let nib = UINib(nibName: "TransactionSectionView", bundle: nil)
        transactionTableView.register(nib, forHeaderFooterViewReuseIdentifier: "TransactionSectionView")
        
        self.sliderLabel.backgroundColor = Color.DARK_RED;
        self.transactionTableView.tableFooterView = UIView()
        
        self.transactionButton.titleLabel?.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        self.analysisButton.titleLabel?.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        
        noDataLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        noDataLabel.text = "No Records Found"

        // Delay execution of my block for 2 seconds.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else {
                return
            }
            
            DispatchQueue.main.async {
                self.buttonActions(self.transactionButton)
            }
        }
    }
    
    @IBAction func buttonActions(_ sender: UIButton) {
        
        if (sender == self.transactionButton && !sender.isSelected)
        {
            self.transactionTableView.separatorStyle = .singleLine

            self.transactionButton.isSelected = true
            self.analysisButton.isSelected = false
            
            self.slideAnimationWith(xCord: 0, tableYCord: self.tableYCordOriginal)
            
            if self.txnsGroupDataArray.isEmpty {
                self.checkAndSetTransactionDetail()
            }
            else {
                self.manageNoDataLabel()
            }
        }
        else if (sender == self.analysisButton && !sender.isSelected)
        {
            self.transactionTableView.separatorStyle = .none

            self.transactionButton.isSelected = false
            self.analysisButton.isSelected = true
            
            self.slideAnimationWith(xCord: self.transactionButton.frame.size.width, tableYCord: self.tableYCordOriginal + 20)
            
            if self.analysisSectionArray.isEmpty {
                self.transactionTableView.reloadData()
                self.getCardAnalysisDetails()
            }
            else {
                self.manageNoDataLabel()
            }
        }
    }
    
    private func slideAnimationWith(xCord: CGFloat, tableYCord: CGFloat) {
        
        UIView.animate(withDuration: 0.25) {
            self.tableTopConstraint.constant = tableYCord
            self.sliderLabelXConstraint.constant = xCord
            self.view.layoutIfNeeded()
        }
    }
    
    private func checkAndSetTransactionDetail() {
        
        if !self.txnsDBDic.isEmpty, let listData = self.txnsDBDic[self.pageNumber]
        {
            CommonUtils.shared().dataToModel(data: listData, type: [AllTransactionsModel].self) { (list) in
                
                self.txnsRawDataArray.append(contentsOf: list)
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
        
        if self.transactionButton.isSelected {
            transactionTableView.isHidden = self.txnsRawDataArray.isEmpty
            topWhiteBG.isHidden = true
        }
        else {
            transactionTableView.isHidden = self.analysisSectionArray.isEmpty
            topWhiteBG.isHidden = transactionTableView.isHidden
        }
        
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

                    self.txnsRawDataArray.append(contentsOf: data)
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
    
    private func getCardAnalysisDetails() {
        let param: [String: Any] = ["mode" : "CardAnalyzeSpending"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let list = responseObj as? [String : Any] {
                
                var analysisArray = [SpendingModel]()
                
                CommonUtils.shared().JSONtoModel(jsonObject: list, type: CardAnalysisModel.self) { data in
                    
                    analysisArray = data.spendings.map({ (model) -> SpendingModel in
                        return SpendingModel(category: model.category, txn_counts: model.txn_counts, amount: model.amount)
                    })
                }
                
                let foodArray = analysisArray.filter { $0.category.lowercased().contains("food") }
                
                analysisArray = analysisArray.filter { !foodArray.contains($0) }
                
                let shoppingArray = analysisArray.filter { $0.category.lowercased().contains("clothing") || $0.category.lowercased().contains("travel")}

                analysisArray = analysisArray.filter { !shoppingArray.contains($0) }

                let serviceArray = analysisArray.filter { $0.category.lowercased().contains("services") }
                
                let othersArray = analysisArray.filter { !serviceArray.contains($0) }
                
                
                self.analysisSectionArray.removeAll()
                self.analysisSectionArray.append(AnalysisSectionModel(title: "Fast Food", catImageName: "food_trans_icon", parentLineColor: .gray, childLineColor: Color.BLUE, list: foodArray))

                self.analysisSectionArray.append(AnalysisSectionModel(title: "Services", catImageName: "service_trans_icon", parentLineColor: Color.DARK_YELLOW, childLineColor: Color.DARK_YELLOW, list: serviceArray))

                self.analysisSectionArray.append(AnalysisSectionModel(title: "Shopping", catImageName: "shopping_trans_icon", parentLineColor: Color.DARK_RED, childLineColor: Color.DARK_RED, list: shoppingArray))

                self.analysisSectionArray.append(AnalysisSectionModel(title: "Other", catImageName: "other_trans_icon", parentLineColor: Color.MILD_GREEN, childLineColor: Color.MILD_GREEN, list: othersArray))
            }
            
            self.manageNoDataLabel()
            
            
        }, failure: { (error, responseObj) in
            
            self.manageNoDataLabel()

        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension TransactionsVC: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        
        if self.transactionButton.isSelected {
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
        else {
            return nil
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if self.transactionButton.isSelected {
            return 52
        }
        else {
            return 0
        }
    }
}

extension TransactionsVC: UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        if self.transactionButton.isSelected {
            return self.txnsGroupDataArray.count
        }
        else {
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if self.transactionButton.isSelected {
            if !self.txnsGroupDataArray.isEmpty {
                let sectionModel = self.txnsGroupDataArray[section]
                return sectionModel.list.count
            }
            return 0
        }
        else {
            return self.analysisSectionArray.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if self.transactionButton.isSelected {
            let cell = tableView.dequeueReusableCell(withIdentifier: "TransactionCell", for: indexPath) as! TransactionCell

            if indexPath.section < self.txnsGroupDataArray.count {
                let sectionModel = self.txnsGroupDataArray[indexPath.section]
                
                if indexPath.row < sectionModel.list.count {
                    let model = sectionModel.list[indexPath.row]
                    
                    cell.setProperties(txRef: model.txRef ?? "" , otherPartyName: model.otherPartyName ?? "", amount: model.amount ?? "", type: model.type ?? "",  date: model.date ?? "" , discrption: model.description)
                }
            }
            
            return cell
        }
        else {
            if !analysisSectionArray.isEmpty {
                let model = analysisSectionArray[indexPath.row]
                
                let identifier = "AnalysisParentCell_\(model.title)"
                var cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? AnalysisParentCell
                
                if cell == nil {
                    tableView.register(UINib(nibName: "AnalysisParentCell", bundle: nil), forCellReuseIdentifier: identifier)
                    cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? AnalysisParentCell
                }
                
                cell!.setProperties(title: model.title, count: model.list.count, arrList: model.list, delegate: self, catImageName: model.catImageName, parentLineColor: model.parentLineColor, childLineColor: model.childLineColor, isFirstCell: (indexPath.row == 0), isLastCell: (indexPath.row == analysisSectionArray.count - 1))
                
                return cell!
            }
 
            return UITableViewCell()
        }
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if self.transactionButton.isSelected {
            if !self.txnsGroupDataArray.isEmpty {
                let sectionModel = self.txnsGroupDataArray[indexPath.section]
                
                // Check if the last row number is the same as the last current data element
                if indexPath.section == self.txnsGroupDataArray.count-1, indexPath.row == sectionModel.list.count - 1 {
                    self.checkAndSetTransactionDetail()
                }
            }
        }
    }
}

extension TransactionsVC: AnalysisParentCellDelegate {
    func reloadCell() {
        self.transactionTableView.reloadData()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01, execute: {
            self.transactionTableView.reloadData()
        })
    }
}

/*
 mode=cardTransactions
 
 
 [{"txRef":"501232419","otherPartyName":"M2P Business","amount":"1000.0","place":"","type":"CREDIT","date":"20-Oct-2020 10:17 PM"},{"txRef":"29421916442","otherPartyName":"HARE KRISHNA FU","amount":"35.4","place":"","type":"DEBIT","date":"20-Oct-2020 09:06 PM"},{"txRef":"696359247","otherPartyName":"M2P Business","amount":"30000.0","place":"","type":"CREDIT","date":"19-Oct-2020 05:09 PM"},{"txRef":"29317727375","otherPartyName":"+TEKRAM BUILDING BHAWA UTHWESTDELHDL IND","amount":"9000.0","place":"","type":"DEBIT","date":"19-Oct-2020 05:07 PM"},{"txRef":"29317480267","otherPartyName":"+TEKRAM BUILDING BHAWA UTHWESTDELHDL IND","amount":"10000.0","place":"","type":"DEBIT","date":"19-Oct-2020 05:05 PM"},{"txRef":"29317583250","otherPartyName":"+TEKRAM BUILDING BHAWA UTHWESTDELHDL IND","amount":"1000.0","place":"","type":"DEBIT","date":"19-Oct-2020 05:02 PM"},{"txRef":"579500795","otherPartyName":"M2P Business","amount":"30000.0","place":"","type":"CREDIT","date":"19-Oct-2020 05:01 PM"},{"txRef":"29316476560","otherPartyName":"+TEKRAM BUILDING BHAWA UTHWESTDELHDL IND","amount":"10000.0","place":"","type":"DEBIT","date":"19-Oct-2020 04:50 PM"},{"txRef":"29316649576","otherPartyName":"+TEKRAM BUILDING BHAWA UTHWESTDELHDL IND","amount":"10000.0","place":"","type":"DEBIT","date":"19-Oct-2020 04:49 PM"},{"txRef":"29316555584","otherPartyName":"+TEKRAM BUILDING BHAWA UTHWESTDELHDL IND","amount":"10000.0","place":"","type":"DEBIT","date":"19-Oct-2020 04:48 PM"},{"txRef":"29216682373","otherPartyName":"ROYAL GREEN WINE SHOP  GURGAON       IND","amount":"1300.0","place":"","type":"DEBIT","date":"18-Oct-2020 04:58 PM"},{"txRef":"29216618850","otherPartyName":"ROYAL GREEN WINE SHOP  GURGAON       IND","amount":"2640.0","place":"","type":"DEBIT","date":"18-Oct-2020 04:57 PM"}]
 
 mode=CardAnalyzeSpending
 
 {"total_spent":283494.2,"spendings":[{"category":"Miscellaneous","amount":"22137.2","txn_counts":"4"},{"category":"TRAVEL\/TRANSPORTATION\/GAS AND FUEL SERVICES","amount":"674","txn_counts":"1"},{"category":"CLOTHING\/SHOES\/ACCESSORIES\/UNIFORMS\/RETAIL STORES\/BUYING AND SELLING SERVICES","amount":"22581","txn_counts":"8"},{"category":"GROCERY STORES\/PHARMACIES\/FOOD SERVICES\/RESTAURANTS","amount":"1648","txn_counts":"2"},{"category":"TRAVEL\/TRANSPORTATION\/GAS AND FUEL SERVICES","amount":"9000","txn_counts":"3"},{"category":"CLOTHING\/SHOES\/ACCESSORIES\/UNIFORMS\/RETAIL STORES\/BUYING AND SELLING SERVICES","amount":"2098","txn_counts":"1"},{"category":"FURNISHINGS\/APPLIANCES\/MAINTENANCE\/HOME","amount":"3529","txn_counts":"10"},{"category":"GROCERY STORES\/PHARMACIES\/FOOD SERVICES\/RESTAURANTS","amount":"4080","txn_counts":"2"},{"category":"GROCERY STORES\/PHARMACIES\/FOOD SERVICES\/RESTAURANTS","amount":"13460","txn_counts":"7"},{"category":"BUSINESS\/PROFESSIONAL\/MISCELLANEOUS SERVICES","amount":"309","txn_counts":"1"},{"category":"FINANCIAL SERVICES","amount":"201500","txn_counts":"22"},{"category":"EDUCATIONAL SERVICES","amount":"2478","txn_counts":"1"}]}
 
 
 
 */
