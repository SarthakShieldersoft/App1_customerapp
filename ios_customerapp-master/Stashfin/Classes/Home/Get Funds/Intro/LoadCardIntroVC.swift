//
//  LoadCardIntroVC.swift
//  Stashfin
//
//  Created by Mac Mini on 09/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


class LoadCardIntroVC: UIViewController {
    
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var nextButton: UIButton!
    
    private var pageControl = DDPageControl()
    private var slides: [UIView] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        slides = createSlides()
        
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
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.LOC_BILL_INTRO_PAGE.rawValue
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false, showReferIcon: false)
        }
    }
    
    @IBAction func submitBtn(_ sender: UIButton) {
        
        if self.pageControl.currentPage < slides.count-1 {
            let width: CGFloat = scrollView.frame.size.width
            let newPosition: CGFloat = scrollView.contentOffset.x + width
            scrollView.setContentOffset(CGPoint(x: newPosition, y: 0), animated: true)
        }
        else {
            CommonHandler.shared().openGetFundsScreen()
        }
    }
    
    private func setupSlideScrollView(){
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
                self.pageControl.center = CGPoint(x: self.scrollView.center.x, y:self.scrollView.frame.origin.y+self.scrollView.frame.size.height)
            }
        }
    }
    
    private func createSlides() -> [UIView] {
        
        let slide1: CommonIntroView = .fromNib()
        
        slide1.setProperties(title: "Use funds at 0% interest", line1: "\nTransfer your funds, repay before/on your bill date at 0% interest\n\nThe free credit period is only available till your bill date", imageName: "bill_date_one", textAlignment: .center)
        
        let slide2: CommonIntroView = .fromNib()
        
        slide2.setProperties(title: "Simple & easy repayment", line1: "\nDon't worry, we will convert the amount into easy installments of your choice if you are unable to pay by your bill date\n\nHence, you wil be required to choose your EMI details before you load your funds", imageName: "bill_date_two", textAlignment: .center)
        
        return [slide1,slide2]
    }
}

extension LoadCardIntroVC: UIScrollViewDelegate {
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
    }
    
    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        // if we are animating (triggered by clicking on the page control), we update the page control
        self.pageControl.updateCurrentPageDisplay()
    }
}
