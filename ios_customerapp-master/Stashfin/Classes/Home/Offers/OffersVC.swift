//
//  OffersVC.swift
//  Stashfin
//
//  Created by Mac Mini on 04/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class OffersCell: UITableViewCell {
    
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
            
    func setProperties(title: String?, date: String?, active: String?, description: String?) {
        
        self.selectionStyle = .none

        bgView.setShadow()
        bgView.setCornerRadius()
        
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        titleLabel.text = title

        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        descriptionLabel.text = description

        if let date = date {
            dateLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(15)
            dateLabel.text = "Expiry Date: \(date)"
        }
        
        statusLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(15)

        if active == "1" {
            statusLabel.text = "Applied"
            statusLabel.textColor = .lightGray
            titleLabel.textColor = .lightGray
            descriptionLabel.textColor = .lightGray
            dateLabel.textColor = .gray
        }
        else {
            if let date = date, let expiry = CustomDateFormatter.shared().getRespectiveDateFromString(inputString: date), Date().compare(expiry) == .orderedDescending {
                //Offer Expired

                statusLabel.text = "Expired"
                statusLabel.textColor = Color.DARK_RED
                titleLabel.textColor = .lightGray
                descriptionLabel.textColor = .lightGray
                dateLabel.textColor = .gray
            }
            else {
                //Offer Available

                statusLabel.text = "Available"
                statusLabel.textColor = Color.MILD_GREEN
                titleLabel.textColor = .black
                descriptionLabel.textColor = .black
                dateLabel.textColor = .black
            }
        }
    }
}

class OffersVC: UIViewController {

    private struct OfferModel: Codable {
        let link: String?
        let short_desc: String?
        let title: String?
        let active: String?
        let full_desc: String?
        let expiry: String?
    }
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var noDataLabel: UILabel!

    private var offerList = [OfferModel]()
    private var textPopupView: CustomPopupView!
    private var selectedOfferLink: String?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        setupView()
        getOfferList()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Offer")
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
        
        noDataLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        noDataLabel.text = "No Data Found"
    }
    
    private func setupTableViewData() {
        
        tableView.isHidden = offerList.isEmpty
        noDataLabel.isHidden = !self.tableView.isHidden

        self.tableView.reloadData()
    }
    
    private func getOfferList() {
        
        let param: [String: Any] = ["mode" : "getOfferData"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["status"] as? String, status.lowercased() == "success" {

                if let payments = dictionary["offer_data"] as? [[String: Any]] {
                    
                    CommonUtils.shared().JSONtoModel(jsonObject: payments, type: [OfferModel].self) { data in
                        self.offerList.append(contentsOf: data)
                    }
                }
                
                self.offerList.sort { ( $0.expiry ?? "" > $1.expiry ?? "" ) }
                self.offerList.sort { ( $0.active ?? "" < $1.active ?? "" ) }

                self.setupTableViewData()
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func showDetailPopup(model: OfferModel) {

        if model.active == "0"
        {
            if self.textPopupView == nil {
                self.textPopupView = .fromNib()
                self.textPopupView?.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                self.view.addSubview(self.textPopupView)
            }

            if let date = model.expiry, let expiry = CustomDateFormatter.shared().getRespectiveDateFromString(inputString: date), Date().compare(expiry) == .orderedDescending {
                //Offer Expired
                self.textPopupView?.setProperties(title: model.title ?? "", message: model.full_desc ?? "", delegate: self, showCloseButton: true, showHeaderImage: true, headerImage: "offer", nextButtonTitle: "Apply", enableNextButton: false)
            }
            else {
                //Offer Available
                self.textPopupView?.setProperties(title: model.title ?? "", message: model.full_desc ?? "", delegate: self, showCloseButton: true, showHeaderImage: true, headerImage: "offer", nextButtonTitle: "Apply", enableNextButton: true)
            }
            
            self.selectedOfferLink = model.link
            self.textPopupView.showPopup()
        }
    }
}

extension OffersVC: CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        if let url = selectedOfferLink {
            let vc = WebPageVC()
            vc.setData(url: url + "/app", urlType: .OFFER)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }
    }
}

extension OffersVC: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.offerList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let model: OfferModel = offerList[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "OffersCell",for:indexPath) as! OffersCell
        cell.setProperties(title: model.title, date: model.expiry, active: model.active, description: model.short_desc)
        
        return cell
    }
}

extension OffersVC: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        showDetailPopup(model: offerList[indexPath.row])
    }
}
