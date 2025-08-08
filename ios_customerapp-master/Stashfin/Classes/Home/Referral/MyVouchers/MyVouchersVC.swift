//
//  MyVouchersVC.swift
//  Stashfin
//
//  Created by Mac New on 06/03/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class MyVouchersVC: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var noDataLabel: UILabel!

    private var modelArray = [VoucherModel]()

    struct VoucherModel: Codable {
        let name: String?
        let image_path: String?
        let reference_id: String?
        let amount: String?
        let expiry_date: String?
        let number: String?
        let pin_number: String?
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        setupView()
        getVouchersDataService()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.MY_VOUCHERS.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "My Vouchers", showBack: true, showMenu: false, showRightMenu: true, showReferIcon: false)
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "My Vouchers", showBack: true, uppercasedTitle: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        noDataLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        noDataLabel.text = "No Records Found"

        tableView.tableFooterView = UIView()
    }
    
    private func setupTableViewData() {
        
        tableView.isHidden = modelArray.isEmpty
        noDataLabel.isHidden = !self.tableView.isHidden

        self.tableView.reloadData()
    }
    
    private func getVouchersDataService() {
        let param: [String: Any] = ["mode" : "myVouchers"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any]
            {
                if let list = dictionary["vouchers"] as? [[String : Any]], !list.isEmpty
                {
                    CommonUtils.shared().JSONtoModel(jsonObject: list, type: [VoucherModel].self) { data in
                        self.modelArray = data
                    }
                }

                self.setupTableViewData()
            }
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension MyVouchersVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return modelArray.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let identifier = "MyVouchersCell_\(indexPath.row)"
        var cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MyVouchersCell
        
        if cell == nil {
            tableView.register(UINib(nibName: "MyVouchersCell", bundle: nil), forCellReuseIdentifier: identifier)
            cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MyVouchersCell
        }
        
        let model = modelArray[indexPath.row]
        cell?.setProperties(model: model, delegate: self)
        return cell!
    }
}

extension MyVouchersVC: MyVoucherCellDelegate {
    func reloadTable() {
        self.tableView.reloadData()
    }
}
