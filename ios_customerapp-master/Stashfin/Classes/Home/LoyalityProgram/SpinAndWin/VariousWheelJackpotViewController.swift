//
//  VariousWheelJackpotViewController.swift
//  SwiftFortuneWheelDemoiOS
//
//  Created by Sherzod Khashimov on 7/10/20.
//  Copyright © 2020 Sherzod Khashimov. All rights reserved.
//

import UIKit
import SwiftFortuneWheel

class VariousWheelJackpotViewController: UIViewController {
    private var spinDataModel = [SpinDataModel]()
    var lastSpinModel : SpinDetailModel?
    @IBOutlet private weak var titleLbl : UILabel!
    @IBOutlet private weak var subTitleLbl : UILabel!
    @IBOutlet private weak var buttonView : NextButtonView!
    @IBOutlet weak var wheelBackgroundView: UIView! {
        didSet {
            wheelBackgroundView.layer.cornerRadius = wheelBackgroundView.bounds.width / 2
            wheelBackgroundView.backgroundColor = UIColor(red: 67/255.0, green: 66/255.0, blue: 66/255.0, alpha: 1)
        }
    }
    
    @IBOutlet weak var wheelControl: SwiftFortuneWheel! {
        didSet {
            wheelControl.configuration = .variousWheelJackpotConfiguration
            wheelControl.slices = slices
            wheelControl.spinImage = "circle"
            wheelControl.pinImage = "arrow-1"
            wheelControl.isSpinEnabled = false
            wheelControl.pinImageViewCollisionEffect = CollisionEffect(force: 15, angle: 30)
            wheelControl.edgeCollisionDetectionOn = false
        }
    }
    
    var modelData : SpinDataModel?
    var prizes =
        [(name: "10",  color: UIColor(red: 241/255.0, green: 196/255.0, blue: 15/255.0, alpha: 1)),
         (name: "20",  color: UIColor(red: 52/255.0, green: 152/255.0, blue: 219/255.0, alpha: 1)),
         (name: "30",  color: UIColor(red: 46/255.0, green: 204/255.0, blue: 113/255.0, alpha: 1)),
         (name: "40",  color: UIColor(red: 231/255.0, green: 76/255.0, blue: 60/255.0, alpha: 1)),
         (name: "50",  color: UIColor(red: 241/255.0, green: 196/255.0, blue: 15/255.0, alpha: 1)),
         (name: "60",  color: UIColor(red: 52/255.0, green: 152/255.0, blue: 219/255.0, alpha: 1)),
         (name: "70",  color: UIColor(red: 46/255.0, green: 204/255.0, blue: 113/255.0, alpha: 1)),
         (name: "80",  color: UIColor(red: 231/255.0, green: 76/255.0, blue: 60/255.0, alpha: 1)),
         (name: "90",  color: UIColor(red: 241/255.0, green: 196/255.0, blue: 15/255.0, alpha: 1)),
         (name: "100", color: UIColor(red: 52/255.0, green: 152/255.0, blue: 219/255.0, alpha: 1)),
         (name: "300", color: UIColor(red: 46/255.0, green: 204/255.0, blue: 113/255.0, alpha: 1))]
    
    lazy var slices: [Slice] = {
        
        var slices: [Slice] = []
        
        for prize in prizes {
            let sliceContent = [Slice.ContentType.text(text: prize.name, preferences: .variousWheelJackpotText)]
            let slice = Slice(contents: sliceContent, backgroundColor: prize.color)
            slices.append(slice)
        }
        
        return slices
    }()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialCOnfigurations()
        callGetSpinData()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        wheelBackgroundView.layer.cornerRadius = wheelBackgroundView.bounds.width / 2
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false, showRightMenu: false, showSnoozeOption: false, showNotificationIcon: false)
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showBack: true, uppercasedTitle: false)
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
    
    func getFinishedIndex() -> Int {
        guard let spinEarnItem = modelData?.spin_detail?.first  , let stashcashValue = spinEarnItem?.spin_eard else {
            return 1
        }
        let index = prizes.firstIndex { prize in
            prize.name == stashcashValue
        }
        guard let finishIndex  = index else {
            return 1
        }
        return finishIndex
    }
    
    private func doInitialCOnfigurations(){
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(25)
        titleLbl.textColor = UIColor.black
        subTitleLbl.font = CustomFont.shared().GETFONT_REGULAR(20)
        subTitleLbl.textColor = UIColor.black
        titleLbl.text = "Spin and earn exciting vouchers and Stashcash"
        subTitleLbl.text = "0/0 chances left"
        setButtonText()
    }
    
    private func setStateOfButton(isEnable : Bool){
        buttonView.nextButton.isEnabled = isEnable
    }
    
    private func setButtonText(){
        buttonView.setProperties(nextBtnTitle: getStashCashValue(), delegate: self, tag: 4002, isEnabled: true)
    }
    
    private func callGetSpinData(){
        
        Webservices.shared().getSpinData(showLoader: true) {[weak self] data in
            self?.modelData = data
            if let spinDetailArr = self?.modelData?.spin_detail , spinDetailArr.count > 0 {
                self?.updateLables()
                self?.setButtonText()
            }
            else {
                self?.setStateOfButton(isEnable: true)
            }
        }
    }
    
    private func getStashCashValue() -> String {
        guard let stashCash = modelData?.spin_detail?.first  , let stashcashValue = stashCash?.spin_cost else {
            return "Spin"
        }
        return "Spin using \(stashcashValue) Stashcash"
    }
    
    private func updateLables(){
        var spinAvailable = 0
        guard let totalSpin = modelData?.spin_available else {
            return
        }
        guard  let spinNum = modelData?.spin_detail?.count else {
            return
        }
        spinAvailable = spinNum
        let spinAvailableText =  "\(spinAvailable) / \(totalSpin)  chances left"
        subTitleLbl.text = spinAvailableText
    }
    
    func callSaveSpin(){
        Webservices.shared().setSpinData(showLoader: true, id: getSpinId()) {[weak self] isSuccess in
            if isSuccess {
                if let spinModel = self?.modelData?.spin_detail?.first{
                    self?.lastSpinModel = spinModel
                }
                self?.modelData?.spin_detail?.removeFirst()
                self?.updateLables()
                self?.setButtonText()
                self?.pushScreen()
                self?.setStateOfButton(isEnable: true)
                if let count = self?.modelData?.spin_detail?.count , count == 0 {
                    self?.setStateOfButton(isEnable: false)
                }
            }
        }
    }
    
    
    func pushScreen(){
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "LoyaltyPopUpVCViewController", storyboardName: Storyboard.HOME) as! LoyaltyPopUpVCViewController
        vc.view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        vc.modalPresentationStyle = .overFullScreen
        vc.configureView(titleText: "Congratulations!", subtitleText: getCoinsWonValue())
        navigationController?.present(vc, animated: true, completion: nil)
    }
    
    private func getAttributedString(string1 :String , string2 : String)  -> NSMutableAttributedString {
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: string1, attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(20)]))
        fullAttributedString.append(NSAttributedString(string: string2, attributes:[.font: CustomFont.shared().GETFONT_BOLD(40)]))
        return fullAttributedString
    }
    
    func getCoinsWonValue() -> NSMutableAttributedString {
        if let item = modelData?.spin_detail?.first , let spinEarn = item?.spin_eard {
            return getAttributedString(string1: "You Won", string2: "\n\(spinEarn) Stashcash")
        }else{
            return getAttributedString(string1: "You Won", string2: "\n\(CommonUtils.shared().getValidatedString(string: lastSpinModel?.spin_eard)) Stashcash")
        }
    }
    
    private func getSpinId() -> String {
        if let item = modelData?.spin_detail?.first , let id = item?.id {
            return id
        }
        return "0"
    }
}

extension VariousWheelJackpotViewController : NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        
        setStateOfButton(isEnable: false)
        if let spinDetail = self.modelData?.spin_detail?.count , spinDetail <= 0 {
            CommonAlert.shared().showAlert(message: "Oops! No chances left. Take a new loan to spin & win.")
            return
        }
        if self.modelData?.spin_detail == nil {
            CommonAlert.shared().showAlert(message: "Oops! No chances left. Take a new loan to spin & win.")
            return
        }
        wheelControl.startRotationAnimation(finishIndex: getFinishedIndex(), continuousRotationTime: 1) { [weak self] (finished) in
            if let spinDetail = self?.modelData?.spin_detail?.count , spinDetail > 0  {
                self?.callSaveSpin()
            }
            else {
                CommonAlert.shared().showAlert(message: "Oops! No chances left. Take a new loan to spin & win.")
                self?.setStateOfButton(isEnable: false)
            }
        }
    }
}
