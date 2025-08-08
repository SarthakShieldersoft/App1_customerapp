//
//  SCIntroVC.swift
//  Stashfin
//
//  Created by Mac New on 31/03/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class SCIntroVC: UIViewController {
    
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var buttonView: NextButtonView!
    
    private var pageControl = DDPageControl()
    private var slides: [UIView] = []
   
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setCardIntroSlides()

        setupSlideScrollView()
        
        buttonView.setProperties(nextBtnTitle: "Apply Now", delegate: self)
        buttonView.isHidden = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false, showRightMenu: false, showNotificationIcon: false, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setCardIntroSlides() {        
        let slide1: SCIntroView = .fromNib()
        slide1.setProperties(iconName: "s_intro_1",
                             title: "What makes the Supplementary Card userful",
                             description: "\n\n- Supplementary card can be used at all ATMs, POS or E-commerce Transactions.\n\n- Extremely handy for household expenses and shopping.")
        
        let slide2: SCIntroView = .fromNib()
        slide2.setProperties(iconName: "s_intro_2",
                             title: "Benefits of the Supplementary Card",
                             description: "\n\n- The Supplementary Card is free. Enjoy zero joining fees or annual fees.\n\n- Share with anyone at no additional cost.")
        
        let slide3: SCIntroView = .fromNib()
        slide3.setProperties(iconName: "s_intro_3",
                             title: "Transfer funds to the Supplementary Card",
                             description: "\n\n- Transfer funds from your Primary Card to the Supplementary Card, Anytime, Anywhere, at no additional cost.\n\n- The balance on your Primary Card will be safe and secure. It cannot be used  by the Supplementary Cardholder.")
        
        let slide4: SCIntroView = .fromNib()
        slide4.setProperties(iconName: "s_intro_4",
                             title: "How to apply for a Supplementary Card",
                             description: "\n\n- Fill a simple application form by clicking on the Apply Now button.\n\n- On Submitting the form, a link will be sent to the Supplementary Card Applicant\'s mobile number.\n\n- The applicant will have to complete three simple steps to initiate the card dispatch process.\n\n- Supplementary cardholder will register the card through the Stashfin App once delivered.\n\n- That\'s it! You can transfer funds from your Primary Card to the Supplementary Card now.")
        
        self.slides = [slide1, slide2, slide3, slide4]
    }
    
    private func setupSlideScrollView(){
        self.view.backgroundColor = Color.LIGHTER_PINK

        scrollView.frame = CGRect(x: 0, y: 0, width: view.frame.width, height: view.frame.height)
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
                self.pageControl.center = CGPoint(x: self.scrollView.center.x, y:self.scrollView.frame.origin.y + self.scrollView.frame.size.height + 10)
            }
        }
    }
}

extension SCIntroVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)

        if let vc = st.instantiateViewController(withIdentifier: "ApplicantDetailVC") as? ApplicantDetailVC {
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }
    }
}

extension SCIntroVC: UIScrollViewDelegate {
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
        pageControl.isHidden = !buttonView.isHidden
    }
    
    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        // if we are animating (triggered by clicking on the page control), we update the page control
        self.pageControl.updateCurrentPageDisplay()
    }
}


