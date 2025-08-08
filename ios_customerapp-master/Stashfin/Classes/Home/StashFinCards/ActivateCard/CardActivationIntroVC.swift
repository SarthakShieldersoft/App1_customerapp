//
//  CardActivationIntroVC.swift
//  Stashfin
//
//  Created by Mac Mini on 20/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class CardActivationIntroVC: UIViewController {
    
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var buttonView: NextButtonView!
    
    private var pageControl = DDPageControl()
    private var slides: [UIView] = []
    private var headerTitle: String!
    private var cardType: CardType!
    
    var isFromDashBoard = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        if self.cardType == .Physical {
           setPhysicalCardIntroSlides()
        }
        else if self.cardType == .Virtual {
           setVirtualCardIntroSlides()
        }
        
        // Delay execution of my block for 2 seconds.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else {
                return
            }
            
            DispatchQueue.main.async {
                self.setupSlideScrollView()
            }
        }
        
        nextButton.layer.cornerRadius = 25
        nextButton.setButtonShadow()
        
        buttonView.setProperties(nextBtnTitle: "Activate", delegate: self)
        buttonView.isHidden = true
        
        if isFromDashBoard{
            showCVP()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.CARD_ACTIVATION_INTRO.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: self.headerTitle, showBack: true, showMenu: false)
        }
    }
    
    private func showCVP(){
        let vc = WebPageVC()
        vc.setData(url: "https://static.stashfin.com/images/cvp.png", urlType: .CVP)
        CommonHandler.shared().currentNavController.present(vc, animated: true, completion: nil)
    }

    
    private func setVirtualCardIntroSlides() {
        self.headerTitle = "Virtual Card"
        
        let slide1: CommonIntroView = .fromNib()
        slide1.setProperties(title: "Access Card details on the App", line1: "All relevant details ie: the Card Number, the Expiry date and the CVV number are visible on the Stashfin App", imageName: "pager_1", showShadowCorner: false, textAlignment: .center)
        
        let slide2: CommonIntroView = .fromNib()
        slide2.setProperties(title: "Secure Transactions", line1: "You will need to verify each transaction using the OTP which you will receive on your registered mobile number", imageName: "shield", showShadowCorner: false, textAlignment: .center)
        
        let slide3: CommonIntroView = .fromNib()
        slide3.setProperties(title: "One Account For Both Cards", line1: "Your account is the same but you now have two different ways of accessing your approved line of credit. Use either your Virtual Card or Physical Card anytime you want", imageName: "whte_house", showShadowCorner: false, textAlignment: .center)
        
        let slide4: CommonIntroView = .fromNib()
        slide4.setProperties(title: "Use Online!", line1: "You can use the Stashfin Virtual Card to transact online even if you are not carrying your Stashfin Physical Card and do not remember your physical card details", imageName: "wallet", showShadowCorner: false, textAlignment: .center)
        
        self.slides = [slide1, slide2, slide3, slide4]
    }
    
    private func setPhysicalCardIntroSlides() {
        self.headerTitle = "Physical Card"

        let slide1: PHCardIntro12View = .fromNib()
        slide1.setProperties(iconName: "card_intro_h2", rowArray: getIntro1Array())
        
        let slide2: PHCardIntro12View = .fromNib()
        slide2.setProperties(iconName: "card_intro_h3", rowArray: getIntro2Array())
        
        let slide3: PHCardIntro3View = .fromNib()
        slide3.setProperties(iconName: "card_intro_h4")
        
        self.slides = [slide1, slide2, slide3]
    }
    
    private func getIntro1Array() -> [RowModel] {
        
        var array = [RowModel]()
        
        array.append(RowModel(icon: "card_intro_5", text: "Take a personal loan on the Card and repay EMIs on time. Hence build a credit history of timely repayment."))
        
        array.append(RowModel(icon: "card_intro_6", text: "Instant access to funds 24x7 365 days a year."))

        array.append(RowModel(icon: "card_intro_1", text: "Get a personal loan in 90 seconds on the Card anytime, anywhere."))

        array.append(RowModel(icon: "card_intro_7", text: "No charge until you load your Card from your approved Line of Credit."))

        array.append(RowModel(icon: "card_intro_8", text: "Recurring line of credit. The principal of the rapid amount gets added back into your line of credit. Access to funds forever!"))

        array.append(RowModel(icon: "card_intro_9", text: "Your approved line of credit may change in case your obligations increase."))
        
        return array
    }
    
    private func getIntro2Array() -> [RowModel] {
        
        var array = [RowModel]()
        
        array.append(RowModel(icon: "card_intro_10", text: "Pay interest only on the funds you load on your Card."))
        
        array.append(RowModel(icon: "card_intro_4", text: "Once you load your card, the entire amount you load will get converted into EMIs, regardless of the amount you use."))

        array.append(RowModel(icon: "card_intro_12", text: "Use the card online and offline including e-commerce websites, swipe machines, ATMs and wallets."))

        array.append(RowModel(icon: "card_intro_3", text: "Withdraw cash from any ATM free of charge."))

        array.append(RowModel(icon: "card_intro_11", text: "View Transaction History, Payment History, Outgoing EMIs, and other important details on the App."))
        
        return array
    }
    
    func setData(cardType: CardType) {
        self.cardType = cardType
    }
    
    @IBAction func submitBtn(_ sender: UIButton) {
        
        if self.pageControl.currentPage < slides.count-1 {
            let width: CGFloat = scrollView.frame.size.width
            let newPosition: CGFloat = scrollView.contentOffset.x + width
            scrollView.setContentOffset(CGPoint(x: newPosition, y: 0), animated: true)
        }
    }
    
    private func setupSlideScrollView(){
        self.view.backgroundColor = Color.LIGHTER_GRAY

        scrollView.contentSize = CGSize(width: scrollView.frame.width * CGFloat(slides.count), height: 0)
        scrollView.isPagingEnabled = true
        scrollView.delegate=self
        
        for i in 0 ..< slides.count {
            slides[i].frame = CGRect(x: scrollView.frame.width * CGFloat(i), y: 0, width: scrollView.frame.width, height: scrollView.frame.height)
            scrollView.addSubview(slides[i])
        }
        
        initializePageControl()
    }
    
    private func initializePageControl() {
        self.pageControl.currentPage = 0
        self.pageControl.numberOfPages = slides.count
        self.pageControl.defersCurrentPageDisplay = true
        self.pageControl.type = DDPageControlTypeOnFullOffEmpty
        self.pageControl.onColor = Color.DARK_RED
        self.pageControl.offColor = .gray
        self.pageControl.indicatorDiameter = 6.0
        self.pageControl.indicatorSpace = 6.0
        self.pageControl.hidesForSinglePage = true
        self.view.addSubview(self.pageControl)
        
        // Delay execution of my block for 2 seconds.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else {
                return
            }
            
            DispatchQueue.main.async {
                self.pageControl.center = CGPoint(x: self.scrollView.center.x, y:self.scrollView.frame.origin.y + self.scrollView.frame.size.height)
            }
        }
    }
}

extension CardActivationIntroVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
        
        if let vc = st.instantiateViewController(withIdentifier: "ActivateCardVC") as? ActivateCardVC {
            vc.setData(cardType: cardType)
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
    }
}

extension CardActivationIntroVC: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // any offset changes
        let pageWidth: CGFloat = scrollView.bounds.size.width
        let fractionalPage: Double = Double(scrollView.contentOffset.x / pageWidth)
        let nearestNumber: Int = Int(lround(fractionalPage))
        
        if self.pageControl.currentPage != nearestNumber {
            self.pageControl.currentPage = nearestNumber
            // if we are dragging, we want to update the page control directly during the drag
            if scrollView.isDragging {
                self.pageControl.updateCurrentPageDisplay()
            }
        }
        
        buttonView.isHidden = (self.pageControl.currentPage != slides.count-1) ? true : false
        nextButton.isHidden = !buttonView.isHidden
    }
    
    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        // if we are animating (triggered by clicking on the page control), we update the page control
        self.pageControl.updateCurrentPageDisplay()
    }
}

