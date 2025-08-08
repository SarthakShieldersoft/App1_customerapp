//
//  SCListVC.swift
//  Stashfin
//
//  Created by Mac New on 01/04/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class SCListCell: UITableViewCell {

    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var iconLabel: UILabel!
    
    func setProperties(index: Int) {
        self.backgroundColor = .white
        self.selectionStyle = .none
        self.accessoryType = .none
    
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: "Jess Kumar",
                                                       attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(17),
                                                                    .foregroundColor: UIColor.black]))
        
        fullAttributedString.append(NSAttributedString(string: "\nName: Jessica Kumar",
                                                       attributes:[.font: CustomFont.shared().GETFONT_REGULAR(15),
                                                                   .foregroundColor: UIColor.black]))

        nameLabel.attributedText = fullAttributedString
            
        iconLabel.layer.cornerRadius = iconLabel.frame.width/2
        iconLabel.layer.masksToBounds = true
        iconLabel.backgroundColor = StoredData.shared().getRandomColor(index: index)
        iconLabel.font = CustomFont.shared().GETFONT_BOLD(19)

        iconLabel.text = "J"
    }
}

class SCListVC: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var addButton: UIButton!

    private struct ApplicantModel: Codable {
        let nick_name: String
    }
    
    private var listDataArray = [ApplicantModel]()

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        setupView()
        getAllCardDetails()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1:"Supplementary Cards" ,showBack: true, showMenu: false)
            header.applyDarkRedTheme()
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        self.view.backgroundColor = .white

        self.tableView.tableFooterView = UIView()

        addButton.setRoundButtonProperties()
        addButton.setTitle("Add Supplementary Card", for: .normal)

        //Remove ApplicantDetailVC and SCIntroVC from navigation stack if user reached SCListVC
        var vcs = CommonHandler.shared().homeNavController.viewControllers
        for controller in vcs.reversed() {
            if controller.isKind(of: ApplicantDetailVC.self) || controller.isKind(of: SCIntroVC.self){
                vcs.remove(at: vcs.firstIndex(of: controller)!)
            }
        }
        CommonHandler.shared().homeNavController.viewControllers = vcs
    }

    func getAllCardDetails() {
        
        let param: [String: Any] = ["mode" : "getAllSuppCardDeatil"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_SUP_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
//            if let list = responseObj as? [[String : Any]] {
//
//                CommonUtils.shared().JSONtoModel(jsonObject: list, type: [AllTransactionsModel].self) { data in
//
//                    self.saveTxnDataInDB(list: data, pageNo: pageNo)
//
//                    self.txnsRawDataArray.append(contentsOf: data)
//                    self.groupMonthWiseAndReloadTxns()
//                }
//            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    @IBAction func addButtonAction(_ sender: Any) {
        CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "ApplicantDetailVC", storyboardName: Storyboard.HOME), animated: true)
    }
}

extension SCListVC: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 5//self.listDataArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        let model: ApplicantModel = listDataArray[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "SCListCell",for:indexPath) as! SCListCell
        cell.setProperties(index: indexPath.row)
        
        return cell
    }
    
}

extension SCListVC: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)

        if let vc = st.instantiateViewController(withIdentifier: "TransferFundsVC") as? TransferFundsVC {
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }
    }
}

