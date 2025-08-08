//
//  RewardsClubDashBoardVCViewController.swift
//  Stashfin
//
//  Created by Kshitij Negi on 31/07/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class RewardsClubDashBoardVC: UIViewController {
    @IBOutlet weak var tableView : UITableView!
    @IBOutlet weak var staticLbl1 : UILabel!
    @IBOutlet weak var stackView1 : UIStackView!
    @IBOutlet weak var stackView2 : UIStackView!
    @IBOutlet weak var button1 : UIButton!
    @IBOutlet weak var button2 : UIButton!
    @IBOutlet weak var button3 : UIButton!
    @IBOutlet weak var button4 : UIButton!
    @IBOutlet weak var lineImgView1 : UIImageView!
    @IBOutlet weak var lineImgView2 : UIImageView!
    @IBOutlet weak var lineImgView3 : UIImageView!
    @IBOutlet weak var lineImgView4 : UIImageView!
    @IBOutlet weak var imgView : UIImageView!
    @IBOutlet weak var earnStashCashButton : UIButton!
    @IBOutlet weak var referEarnCodeLbl : UILabel!
    @IBOutlet weak var shareCodeLbl : UILabel!

    let model = RewardsClubDashBoardViewModel()
    var modelData = RewardsClubDataModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
        callRewardsClubDataService()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Stashfin Rewards Club", showBack: true, showMenu: false, showRightMenu: true, showSnoozeOption: false, showReferIcon: false)
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "Stashfin Rewards Club", showBack: true, isTransparentHeader: true, uppercasedTitle: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let header = CommonHandler.shared().headerHomeView{
            header.isHidden = true
        }
        if let header = CommonHandler.shared().journeyHeaderView{
            header.isHidden = true
        }
    }
    
    private func doInitialConfigurations(){
        referEarnCodeLbl.textColor = UIColor.white
        shareCodeLbl.textColor = UIColor.white
        shareCodeLbl.font = CustomFont.shared().GETFONT_REGULAR(10)
        referEarnCodeLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(15)
        referEarnCodeLbl.text = "Refer & Earn\n \(CommonUtils.shared().getValidatedString(string: modelData.refer_code))"
        shareCodeLbl.text = "Share Code"
        
        stackView1.backgroundColor = Color.LIGHTER_GRAY
        stackView2.backgroundColor = Color.LIGHTER_GRAY
        tableView.register(UINib(nibName: "ButtonCell", bundle: nil), forCellReuseIdentifier: "ButtonCell")
        tableView.tableFooterView = UIView()
        let attributedString = NSMutableAttributedString()
        attributedString.attributedText("Stashcash\n", color: UIColor.black, font:CustomFont.shared().GETFONT_SEMI_BOLD(20))
        attributedString.append((NSAttributedString(string: modelData.total_stash_cash?.get() ?? "0",
                                                    attributes: [ .font: CustomFont.shared().GETFONT_BOLD(40)])))
        staticLbl1.attributedText = attributedString
        earnStashCashButton.setTitle("How to earn Stashcash?", for: .normal)
        earnStashCashButton.setTitleColor(UIColor.red, for: .normal)
        earnStashCashButton.setUnderline()
        tableView.reloadData()
    }
    
    private func popOver(sender : UIButton , titleText : String? = "") {
        let st = UIStoryboard(name: Storyboard.SIMPLE_LIST, bundle: nil)
        if let vc = st.instantiateViewController(withIdentifier: "LoyaltyPopOverVC") as? LoyaltyPopOverVC {
            let _ = vc.view
            vc.setData(delegate: self, title: titleText, width: 200 , height: 100)
            if let popoverPresentationController = vc.popoverPresentationController {
                if let vc = CommonHandler.shared().currentNavController.viewControllers.last {
                    vc.resignFirstResponder()
                    vc.view.endEditing(true)
                }
                popoverPresentationController.permittedArrowDirections = .down
                popoverPresentationController.sourceView = sender
                popoverPresentationController.sourceRect = sender.bounds
                popoverPresentationController.delegate = self
                CommonHandler.shared().currentNavController.present(vc, animated: true, completion: nil)
            }
        }
    }
    
    private func callRewardsClubDataService(){
        Webservices.shared().getRewardsClubData(showLoader: true) { [weak self] parsedJson in
            guard let responseData = parsedJson else{
                return
            }
            self?.modelData =  responseData
            StoredData.shared().totalStashCash = self?.modelData.total_stash_cash?.get()
            let attributedString = NSMutableAttributedString()
            attributedString.attributedText("Stashcash\n", color: UIColor.black, font:CustomFont.shared().GETFONT_SEMI_BOLD(20))
            attributedString.append((NSAttributedString(string: self?.modelData.total_stash_cash?.get() ?? "0",
                                                        attributes: [ .font: CustomFont.shared().GETFONT_BOLD(40)])))
            self?.staticLbl1.attributedText = attributedString
            self?.setUpButtonViews()
            self?.referEarnCodeLbl.text = "Refer & Earn\n \(CommonUtils.shared().getValidatedString(string: self?.modelData.refer_code))"
        }
    }
    
    private func setViewForStashCash(){
        
        let timerImage = UIImage(named: "Timer")
        
        button1.setImage(timerImage, for: .normal)
        button1.isEnabled = true
        lineImgView1.image = UIImage(named: "grayLine")
        
        button2.setImage(timerImage, for: .normal)
        button2.isEnabled = true
        lineImgView2.image = UIImage(named: "grayLine")
        
        button3.setImage(timerImage, for: .normal)
        button3.isEnabled = true
        lineImgView3.image = UIImage(named: "grayLine")
        
        button4.setImage(timerImage, for: .normal)
        button4.isEnabled = true
        lineImgView4.image = UIImage(named: "grayLine")
        
    }
    
    private func setUpButtonViews(){
        let timerImage = UIImage(named: "Timer")
        let yellowColor = UIColor(red: 236/255.0, green: 198/255.0, blue: 67/255.0, alpha: 1)
        button1.setCornerRadius(radius: 25)
        button2.setCornerRadius(radius: 25)
        button3.setCornerRadius(radius: 25)
        button4.setCornerRadius(radius: 25)
        
        let totalStashCash = modelData.total_stash_cash?.get() ?? "0"
        guard let totalStashCashInt = Double(totalStashCash) else {
            return
        }
        guard let coinsValueArr = modelData.coins_values else {
            setViewForStashCash()
            return
        }
        
        if totalStashCashInt == 1.0 {
            button1.setTitle("1", for: .normal)
            button1.backgroundColor = yellowColor
            button1.isEnabled = false
            button2.setImage(timerImage, for: .normal)
            button3.setImage(timerImage, for: .normal)
            button4.setImage(timerImage, for: .normal)
            lineImgView1.image = UIImage(named: "mixLine")
            lineImgView2.image = UIImage(named: "grayLine")
            lineImgView3.image = UIImage(named: "grayLine")
            lineImgView4.image = UIImage(named: "grayLine")
            return
        }
        if totalStashCashInt > 1.0 {
            button1.setTitle("1", for: .normal)
            button1.backgroundColor = yellowColor
            button1.isEnabled = false
            lineImgView1.image = UIImage(named: "line")
        }else{
            button1.setImage(timerImage, for: .normal)
            button2.setImage(timerImage, for: .normal)
            button3.setImage(timerImage, for: .normal)
            button4.setImage(timerImage, for: .normal)
            button1.isEnabled = true
            button2.isEnabled = true
            button3.isEnabled = true
            button4.isEnabled = true
            lineImgView1.image = UIImage(named: "grayLine")
            lineImgView2.image = UIImage(named: "grayLine")
            lineImgView3.image = UIImage(named: "grayLine")
            lineImgView4.image = UIImage(named: "grayLine")
            return
        }
        guard let coinValue = coinsValueArr[0] else {
            return
        }
        guard let coinValueInt = Double(coinValue) else {
            return
        }
        if totalStashCashInt == coinValueInt {
            button2.setTitle(numberformatter(numberInString: coinValue), for: .normal)
            button2.backgroundColor = yellowColor
            button2.isEnabled = false
            button3.setImage(timerImage, for: .normal)
            button4.setImage(timerImage, for: .normal)
            lineImgView2.image = UIImage(named: "mixLine")
            lineImgView3.image = UIImage(named: "grayLine")
            lineImgView4.image = UIImage(named: "grayLine")
            return
        }
        if totalStashCashInt > coinValueInt {
            button2.setTitle(numberformatter(numberInString: coinValue), for: .normal)
            button2.backgroundColor = yellowColor
            button2.isEnabled = false
            lineImgView2.image = UIImage(named:"line")
        }else{
            if formulaCalculatorForValue(score: totalStashCashInt , value: coinValueInt) {
                lineImgView1.image = UIImage(named:"line")
                lineImgView2.image = UIImage(named:"grayLine")
            }else{
                lineImgView1.image = UIImage(named:"line")
                lineImgView2.image = UIImage(named:"mixLine")
            }
            lineImgView3.image = UIImage(named:"grayLine")
            lineImgView4.image = UIImage(named:"grayLine")
            button2.setImage(timerImage, for: .normal)
            button2.isEnabled = true
            button3.setImage(timerImage, for: .normal)
            button3.isEnabled = true
            button4.setImage(timerImage, for: .normal)
            button4.isEnabled = true
            return
        }
        guard let coinValue2 = coinsValueArr[1] else {
            return
        }
        guard let coinValue2Int = Double(coinValue2) else {
            return
        }
        if totalStashCashInt == coinValue2Int {
            button3.setTitle(numberformatter(numberInString: coinValue2), for: .normal)
            button3.backgroundColor = yellowColor
            button3.isEnabled = false
            button4.setImage(timerImage, for: .normal)
            lineImgView3.image = UIImage(named:"mixLine")
            lineImgView4.image = UIImage(named: "grayLine")
            return
        }

        if totalStashCashInt >= coinValue2Int {
            button3.setTitle(numberformatter(numberInString: coinValue2), for: .normal)
            button3.backgroundColor = yellowColor
            button3.isEnabled = false
            lineImgView3.image = UIImage(named:"line")
        }else{
            if formulaCalculatorForValue(score: totalStashCashInt , value: coinValue2Int) {
                lineImgView2.image = UIImage(named:"line")
                lineImgView3.image = UIImage(named:"grayLine")
            }else{
                lineImgView2.image = UIImage(named:"line")
                lineImgView3.image = UIImage(named:"mixLine")
                lineImgView4.image = UIImage(named:"grayLine")
            }
            lineImgView4.image = UIImage(named:"grayLine")
            button3.setImage(timerImage, for: .normal)
            button3.isEnabled = true
            button4.setImage(timerImage, for: .normal)
            button4.isEnabled = true
            return
        }
        guard let coinValue3 = coinsValueArr[2] else {
            return
        }
        guard let coinValue3Int = Double(coinValue3) else {
            return
        }
        if totalStashCashInt == coinValue3Int {
            button4.setTitle(numberformatter(numberInString: coinValue3), for: .normal)
            button4.backgroundColor = yellowColor
            button4.isEnabled = false
            lineImgView4.image = UIImage(named:"mixLine")
            return
        }

        if totalStashCashInt > coinValue3Int {
            button4.setTitle(numberformatter(numberInString: coinValue3), for: .normal)
            button4.backgroundColor = yellowColor
            button4.isEnabled = false
            lineImgView4.image = UIImage(named:"line")
        }else{
            if formulaCalculatorForValue(score: totalStashCashInt , value: coinValue3Int) {
                lineImgView3.image = UIImage(named:"line")
                lineImgView4.image = UIImage(named:"grayLine")
            }else{
                lineImgView3.image = UIImage(named:"line")
                lineImgView4.image = UIImage(named:"mixLine")
            }
            button4.setImage(timerImage, for: .normal)
            button4.isEnabled = true
        }
    }
    
    private func formulaCalculatorForValue(score :Double , value :Double) -> Bool{
        let doubleScore = Double(score)
        let doubleValue = Double(value)
        let fiftyPercent = Double(doubleValue) * 50/100
        if doubleScore <= fiftyPercent {
            return true
        }else{
            return false
        }
    }
    
    private func numberformatter(numberInString: String) -> String{
        if let number = Int(numberInString) {
            return number >= 1000 ? "\(Int(number/1000))K" : numberInString
        }
        else{
            return numberInString
        }
    }
    
    private func setStateOfButton(button : UIButton , isEnable : Bool){
        button.isEnabled = isEnable
    }
    
    
    @IBAction func didTapOnFirstCircle(sender : UIButton){
        popOver(sender: sender , titleText:  "Earn 1 Stashcash to play Spin the Wheel")
    }
    
    @IBAction func didTapOnSecondCircle(sender : UIButton){
        if let titlestr = modelData.coins_values?[0] {
            popOver(sender: sender , titleText: "Earn \(titlestr) Stashcash to play Spin the Wheel")
        }else{
            popOver(sender: sender , titleText:"Earn 150 Stashcash to play Spin the Wheel")
        }
    }
    
    @IBAction func didTapOnThirdCircle(sender : UIButton){
        if let titlestr = modelData.coins_values?[1] {
            popOver(sender: sender , titleText: "Earn \(titlestr) Stashcash to redeem your coins")
        }else{
            popOver(sender: sender , titleText:"Earn 500 Stashcash to redeem your coins")
        }
    }
    
    @IBAction func didTapOnFourthCircle(sender : UIButton){
        if let titlestr = modelData.coins_values?[2] {
            popOver(sender: sender , titleText:"Reach \(titlestr) milestone to unlock exciting prizes")
        }else{
            popOver(sender: sender , titleText:"Reach 10K milestone to unlock exciting prizes")
        }
    }
    
    @IBAction func earnStashCashButtonClicked(_ sender: Any) {
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "StashCoinInfoVC", storyboardName: Storyboard.MYREFERRALS) as! StashCoinInfoVC
        CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
    }
    
    @IBAction func referAndEarnClicked(_ sender : UIButton? = nil){
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "ReferEarnVC", storyboardName: Storyboard.MYREFERRALS) as! ReferEarnVC
        vc.referCode = modelData.refer_code
        vc.view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        vc.modalPresentationStyle = .overCurrentContext
        CommonHandler.shared().currentNavController.present(vc, animated: true, completion: nil)
    }
    
    @IBAction func spinTheWheelClicked(_ sender : UIButton){
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "SpinTheWheelPopUpVC", storyboardName: Storyboard.HOME) as! SpinTheWheelPopUpVC
        vc.view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        vc.modalPresentationStyle = .overCurrentContext
        vc.setProperties(title: "Play 'Spin The Wheel' game to earn Stashcash and exciting vouchers" ,delegate: self , headerImage: "wheel", isSpinEnable : modelData.spin_enable ?? false)
        CommonHandler.shared().currentNavController.present(vc, animated: true, completion: nil)
    }
}

extension RewardsClubDashBoardVC : UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return model.getMenuArray().count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ButtonCell", for: indexPath) as! ButtonCell
        cell.separator(hide: true)
        cell.setProperties()
        let item = model.getMenuArray()[indexPath.row]
        if let imgName = item.imageName{
            cell.button.setImage(UIImage(named: imgName), for: .normal)
            cell.button.setTitle( item.title, for: .normal)
            cell.backgroundColor = Color.LIGHTER_GRAY
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if(indexPath.row == 0){
            let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "MyReferralsVC", storyboardName: Storyboard.MYREFERRALS) as! MyReferralsVC
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
        else if indexPath.row == 1 {
            let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "RedeemStashCashVC", storyboardName: Storyboard.HOME) as! RedeemStashCashVC
            vc.setData(points: modelData.total_stash_cash?.get(), emiRedeem: modelData.emi_redeem, voucherRedeem: modelData.voucher_redeem)
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
        else if indexPath.row == 2{
            let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "MyRewardsVC", storyboardName: Storyboard.HOME) as! MyRewardsVC
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
        else if indexPath.row == 3{
            let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "MyVouchersVC", storyboardName: Storyboard.HOME) as! MyVouchersVC
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
        else if indexPath.row == 4{
            let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "RewardsHistoryViewController", storyboardName: Storyboard.HOME) as! RewardsHistoryViewController
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
    }
}
extension RewardsClubDashBoardVC : SpinTheWheelPopUpVCDelegate {
    func submitAction(tag: Int) {
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "VariousWheelJackpotViewController", storyboardName: Storyboard.HOME) as! VariousWheelJackpotViewController
        CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
    }
}
extension RewardsClubDashBoardVC : UIPopoverPresentationControllerDelegate {
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
        return .none
    }
    
    func popoverPresentationControllerShouldDismissPopover(_ popoverPresentationController: UIPopoverPresentationController) -> Bool {
        return true
    }
}
extension RewardsClubDashBoardVC : LoyaltyPopOverVCDelegate {
    func didTapOnCancel(tag: Int) {
        
    }
}
