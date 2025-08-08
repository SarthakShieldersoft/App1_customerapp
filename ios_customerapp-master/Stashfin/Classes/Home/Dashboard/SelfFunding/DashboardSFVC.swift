//
//  DashboardSFVC.swift
//  Stashfin
//
//  Created by Mac on 27/06/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit


//Self funding Dashboard
class DashboardSFVC: UIViewController {
    
    struct BannerModel: Codable {
        let image_url: String?
        let landing_page: String?
        let web_url: String?
    }
    
    @IBOutlet weak var cardBgView: UIView!
    @IBOutlet weak var cashbackView: MyCashbackView!
    @IBOutlet weak var addFundView: AddFundsView!
    
    var cardCarousel: iCarousel!
    
    var carouselModelArray: [UIView] = []

    private var congratsPopUp: SFCongratsPopUp!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        
        setupView()
        showCongralutaionPopup()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.DASHBOARD.rawValue
        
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
    
    private func showCongralutaionPopup() {
        if let custID = StoredData.shared().getCustomerID()
        {
            let key = "\(UserDefaultKey.FIRST_TIME)_SELF_FUNDING_CONGRATS_\(custID)"
            
            if CommonUtils.shared().getDataFromSecretUserDefault(key: key) == nil
            {
                if self.congratsPopUp == nil {
                    self.congratsPopUp = .fromNib()
                    self.congratsPopUp.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                    self.congratsPopUp.setProperties(delegate: self)
                    AppDelegate.instance.window?.addSubview(self.congratsPopUp)
                }
                self.congratsPopUp.showPopup()
                
                CommonUtils.shared().saveData(value: true, key: key)
            }
        }
    }
    
    private func setupView() {
        
        self.view.backgroundColor = .white
        self.navigationController?.navigationBar.isHidden = true
        
        cardCarousel = iCarousel()
        cardCarousel.type = .coverFlow
        cardCarousel.backgroundColor = .white
        cardBgView.addSubview(cardCarousel)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) {
            DispatchQueue.main.async {
                self.cardCarousel.frame = CGRect(x: 0, y: 0, width: self.cardBgView.frame.size.width, height: self.cardBgView.frame.size.height)
                self.cardCarousel.dataSource = self
                self.getOfferBannerList()
            }
        }
        
        cashbackView.setProperties()
        addFundView.setProperties()
    }
    
    private func getOfferBannerList() {
        
        self.carouselModelArray.removeAll()
        
        if StoredData.shared().hasCard(vendorType: .OLD, cardType: .Virtual), StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Virtual)
        {
            let cardView = HorizontalCardView(frame: cardCarousel.frame)
            cardView.setProperties(model: StoredData.shared().cardDataModel?.cards?.virtual, cardType: .Virtual)

            self.carouselModelArray.append(cardView)
        }
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V3_API_URL+"get-offer-banners", httpMethod: "GET", autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let results = dictionary["results"] as? [String: Any], let data = results["general"] as? [[String: Any]] {
                
                CommonUtils.shared().JSONtoModel(jsonObject: data, type: [BannerModel].self) { data in
                    
                    for model in data {
                        let cardView = P2PCardView(frame: self.cardCarousel.frame)
                        cardView.setProperties(cardImageUrl: model.image_url, onClick: { isSuccess in
                            switch model.landing_page {
                            case "self_funding_rejected_intro":
                                self.knowMoreButtonAction(tag: 100)

                            default:
                                break
                            }
                        })
                        self.carouselModelArray.append(cardView)
                    }
                }
            }
            
            self.cardCarousel.reloadData()
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (error) in })
    }
}

extension DashboardSFVC: iCarouselDataSource {
    
    func numberOfItems(in carousel: iCarousel) -> Int {
        return self.carouselModelArray.count
    }
    
    func carousel(_ carousel: iCarousel, viewForItemAt index: Int, reusing view: UIView?) -> UIView {
        return self.carouselModelArray[index]
    }
}

extension DashboardSFVC: SFCongratsDelegate {
    func knowMoreButtonAction(tag: Int) {
        CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "SFIntroVC", storyboardName: Storyboard.SELF_FUNDING), animated: true)
    }
}
