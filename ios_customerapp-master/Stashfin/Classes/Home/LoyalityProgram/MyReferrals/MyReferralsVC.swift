//
//  ViewController.swift
//  expandabletableviewcell
//
//  Created by ST-MacBookpro on 23/06/22.
//

import UIKit

class CustomCellHeader : UITableViewCell{
    
    @IBOutlet weak var navigationdown: UIImageView!
    @IBOutlet weak var namelbl: UILabel!
    @IBOutlet weak var stashcoin: UILabel!
    @IBOutlet weak var separatordown: UILabel!
    @IBOutlet weak var stashcoinimage: UIImageView!
    
    func setproperties(datamodel : HeaderCell) {
        
        namelbl.text = datamodel.name
        namelbl.font = CustomFont.shared().GETFONT_BOLD(17)
        if(!datamodel.isOpened){
            stashcoinimage.image = UIImage(named: "referralcoin")
            stashcoin.text = "\(datamodel.stashCoin)"
            navigationdown.image = UIImage(named: "downarrow")
            separatordown.backgroundColor = Color.LIGHT_GRAY
        }
    }
}

class CustomCellBody : UITableViewCell{
    
    @IBOutlet weak var seperatedown: UILabel!
    @IBOutlet weak var seperateup: UILabel!
    @IBOutlet weak var componentwisecoin: UILabel!
    @IBOutlet weak var componentlbl: UILabel!
    @IBOutlet weak var statusimg: UIImageView!
    @IBOutlet weak var stashcoinbody: UIImageView!
    
    func setproperties(datamodel : BodyCell, islastcell : Bool) {
        componentlbl.text = datamodel.components
        componentlbl.font = CustomFont.shared().GETFONT_REGULAR(15)
        if(datamodel.status == 0){
            componentlbl.textColor = .gray
            statusimg.image = UIImage(named: "referraldisapproved")
        }else{
            componentlbl.textColor = .black
            statusimg.image = UIImage(named: "referralapproved")
        }
        componentwisecoin.text = "\(datamodel.componentWiseStashCash)"
        
        if(islastcell){
            componentlbl.text = "Total Stashcash Earned"
            statusimg.image = UIImage(named: "uparrow")
            seperateup.backgroundColor = Color.LIGHT_GRAY
            seperatedown.backgroundColor = Color.LIGHT_GRAY
        }
    }
}


class MyReferralsVC: UIViewController {
    
    struct MyReferralModel : Codable{
        let data : [Data]
        let status : String
        let customer_id : String
        let landing_page : String
        let stasheasy_site : String
        let redirect_url : String
        
        struct  Data : Codable{
            let r_customer_id : String
            let r_name : String
            let r_stash_earn : Int
            let r_stash_earn_history : [R_stash_earn_history]
            
            struct R_stash_earn_history : Codable{
                let title : String
                let stash_earn : Int
                let status : Int
                let message : String
            }
        }
    }

    
    @IBOutlet weak var referralfoundview: UIView!
    @IBOutlet weak var noreferralfoundview: UIView!
    @IBOutlet weak var myreferralslabel: UILabel!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var refernow: UIButton!
    @IBOutlet weak var noreferralfoundlabel: UILabel!
    
    
    @IBAction func onPressReferNow(_ sender: Any) {
        if let vc = CommonUtils.shared().getSpecificVC(targetClass: RewardsClubDashBoardVC.self, navController: CommonHandler.shared().currentNavController) as? RewardsClubDashBoardVC
        {
            vc.referAndEarnClicked(nil)
        }
    }
    
    
    private var list = [HeaderCell]()
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Earn from your referrals", showBack: true, showMenu: false, showRightMenu: true, showSnoozeOption: false, showReferIcon: false)
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "Earn from your referrals", showBack: true, isTransparentHeader: true, uppercasedTitle: false)
        }

    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
        if let header = CommonHandler.shared().journeyHeaderView{
            header.isHidden = true
        }

    }
    
    private func setupView(){
        myreferralslabel.text = "Referral Names"
        myreferralslabel.font = CustomFont.shared().GETFONT_BOLD(18)
        fetchReferrals()
    }
    
    private func fetchReferrals(){
        let param: [String : Any] = ["mode" : "my_referral_list"]
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { [self] (header, responseObj) in

            if let objdict = responseObj as? [String : Any]{
                CommonUtils.shared().JSONtoModel(jsonObject: objdict, type: MyReferralModel.self) { data in
                    
                    for rowdata in data.data{
                        var bodycelllist : [BodyCell] = []
                        for expandedcell in rowdata.r_stash_earn_history{
                            
                            
                            bodycelllist.append(BodyCell(components: expandedcell.title, componentWiseStashCash: expandedcell.stash_earn, status: expandedcell.status))
                        }
                        
                        bodycelllist.append(BodyCell(components:"", componentWiseStashCash: rowdata.r_stash_earn, status: 0))
                        
                        self.list.append(HeaderCell(name: rowdata.r_name, stashCoin: rowdata.r_stash_earn, bodycells: bodycelllist))
                        
                    }
                }
            }
                
            list.isEmpty ? shownoreferralfound() : showreferralfound()

        }, failure: { (error, responseObj) in
            if let error = error{
                CommonAlert.shared().showAlert(message: error)
            }
        }, noNetwork: { (noNetwork) in

        })

    }
    
    private func  showreferralfound() {
        tableView.reloadData()
    }
    
    private func shownoreferralfound(){
        referralfoundview.isHidden = true
        let attributedtext = NSMutableAttributedString()
        attributedtext.append(NSMutableAttributedString(string:"No referral found.", attributes: [.font: CustomFont.shared().GETFONT_BOLD(20)]))
        attributedtext.append(NSMutableAttributedString(string: "\n\nLooks like you haven't referred your friends to Stashfin yet. Earn exciting rewards by sharing your unique Referral Code.", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(18)]))
        noreferralfoundlabel.attributedText = attributedtext
            
        refernow.setTitle("Refer Now", for: .normal)
        refernow.setUnderline(color: .black, font: CustomFont.shared().GETFONT_SEMI_BOLD(18))

    }
}


extension MyReferralsVC : UITableViewDelegate, UITableViewDataSource{
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return list.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let sectionvar = list[section]
        
        if(sectionvar.isOpened){
            return sectionvar.bodycells.count + 1
        }else{
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let header = tableView.dequeueReusableCell(withIdentifier: "header", for: indexPath) as! CustomCellHeader
        let body = tableView.dequeueReusableCell(withIdentifier: "body", for: indexPath) as! CustomCellBody
        let lastofbody = tableView.dequeueReusableCell(withIdentifier: "lastofbody", for: indexPath) as! CustomCellBody

        if(indexPath.row == 0) {
            let dataforsection = list[indexPath.section]
            header.setproperties(datamodel: dataforsection)
            return header
        }
        else if(list[indexPath.section].bodycells.count == indexPath.row){
            let dataofbody = list[indexPath.section].bodycells[indexPath.row-1]
            lastofbody.setproperties(datamodel: dataofbody, islastcell: true)
            return lastofbody
        }
        else{
            body.separator(hide: true)
            let dataofbody = list[indexPath.section].bodycells[indexPath.row-1]
            body.setproperties(datamodel: dataofbody, islastcell: false)
            return body
        }
    }
        
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if( (indexPath.row == 0 && !list[indexPath.section].isOpened) || indexPath.row == list[indexPath.section].bodycells.count){
            list[indexPath.section].isOpened = !list[indexPath.section].isOpened
            tableView.reloadSections([indexPath.section], with: .fade)
            tableView.reloadRows(at: [indexPath], with: .fade)
        }
    }
}

