//
//  CBCreditIntroVC.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 12/12/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

class CBCreditIntroVC: UIViewController {
    
    @IBOutlet weak var faqBtn: UIButton!
    @IBOutlet weak var applyNowBtn: NextButtonView!
    @IBOutlet weak var scrollView: UIScrollView!
    
    private var pageControl = DDPageControl()
    private var slides: [UIView] = []
    
    override func viewDidLoad() {
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setupView(){
        faqBtn.setTitle("FAQs", for: .normal)
        faqBtn.setUnderline()

        applyNowBtn.setProperties(nextBtnTitle: "Apply Now", delegate: self)

        setIntroCardSlides()

        // Delay execution of my block for 2 seconds.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else {
                return
            }
            
            DispatchQueue.main.async {
                self.setupSlideScrollView()
            }
        }
    }
    
    private func setupSlideScrollView(){
        scrollView.contentSize = CGSize(width: scrollView.frame.width * CGFloat(slides.count), height: 0)
        scrollView.isPagingEnabled = true
        scrollView.delegate = self
        
        for i in 0 ..< slides.count {
            slides[i].frame = CGRect(x: scrollView.bounds.width * CGFloat(i), y: 0, width: scrollView.frame.width, height: scrollView.frame.height)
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
    
    private func setIntroCardSlides() {

        let slide1: PHCardIntro12View = .fromNib()
        slide1.setProperties(iconName: "cb_intro1", heading: "\nStashfin Credit Builder\n\n", rowArray: getIntro1Array())
        
        let slide2: PHCardIntro12View = .fromNib()
        slide2.setProperties(iconName: "cb_intro2", heading: "\nBenefits of Stashfin Credit Builder\n\n", rowArray: getIntro2Array())
                
        self.slides = [slide1, slide2]
    }
    
    private func getIntro1Array() -> [RowModel] {
        
        var array = [RowModel]()
        
        array.append(RowModel(icon: "cb_i1", text: "Improve credit history & credit score"))
        
        array.append(RowModel(icon: "cb_i2", text: "No fixed deposit, security or collateral needed"))

        array.append(RowModel(icon: "cb_i3", text: "Approval in 5 minutes"))

        array.append(RowModel(icon: "cb_i4", text: "Small Membership Fees"))
        
        return array
    }
    
    private func getIntro2Array() -> [RowModel] {
        
        var array = [RowModel]()
        
        array.append(RowModel(icon: "cb_i5", text: "Get an instant loan of amount up to Rs 30,000"))
        
        array.append(RowModel(icon: "cb_i6", text: "Repay on time and build your credit score"))

        array.append(RowModel(icon: "cb_i7", text: "Become eligible for higher amounts"))

        array.append(RowModel(icon: "cb_i8", text: "Become eligible for Stashfin's premium Credit Line with limit upto Rs 5,00,000"))
        
        return array
    }
    
    @IBAction func faqButtonAction(_ sender: Any) {
        let vc = WebPageVC()
        vc.setData(url: ServiceUrl.FAQ_LINK, urlType: .WEB_LINK)
        CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
    }
}

extension CBCreditIntroVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {        
        let param = ["mode" : "cb_intro_submit"]

        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                    CommonHandler.shared().navigateToScreen(id: page)
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension CBCreditIntroVC: UIScrollViewDelegate {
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
