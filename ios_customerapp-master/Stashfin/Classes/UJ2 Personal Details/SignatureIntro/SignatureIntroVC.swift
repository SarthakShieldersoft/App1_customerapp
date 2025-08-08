//
//  SignatureIntroVC.swift
//  Stashfin
//
//  Created by Mac on 18/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


class SignatureIntroVC: UIViewController {
    
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var helpBtnView: NeedHelpButtonView!
    @IBOutlet weak var helpBtnViewHeight: NSLayoutConstraint!

    private var pageControl = DDPageControl()
    private var slides: [UIView] = []
    private var pManager: PhotoManager?
    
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
        
        buttonView.setProperties(nextBtnTitle: "Next", delegate: self)
        buttonView.isHidden = true
        
        self.helpBtnView.setProperties(pageName: .signature)
        helpBtnViewHeight.constant = self.helpBtnView.showHelpButton() ? 50 : 0
        helpBtnView.isHidden = buttonView.isHidden
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            //When user comes from Profile
            header.setTitleWith(line1: "Signature", showBack: true, showMenu: false, showRightMenu: false, showNotificationIcon: false)
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showRightMenu: true, showReferIcon: true, isTransparentHeader: true)
        }
        
        //CASE-1: 
        scrollView.isHidden = false
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
        //CASE-1: During slow navigation to back screen - some images overlap to previous screen content
        scrollView.isHidden = true
    }
    
    private func createSlides() -> [UIView] {
        
        let slide1: CommonIntroView = .fromNib()
        slide1.setProperties(title: "Signature", line1: "Please sign on a blank white paper. Your signature should match with the signature that you have submitted on your banking documents.", imageName: "signature_1", showShadowCorner: false, textAlignment: .center)
        
        let slide2: CommonIntroView = .fromNib()
        slide2.setProperties(title: "Click Photo", line1: "Capture the signature clearly with your phone camera", imageName: "signature_2", showShadowCorner: false, textAlignment: .center)
        
        let slide3: CommonIntroView = .fromNib()
        slide3.setProperties(title: "Upload Photo", line1: "Crop and adjust image of signature before uploading", imageName: "signature_3", showShadowCorner: false, textAlignment: .center)
        
        let slide4: CommonIntroView = .fromNib()
        slide4.setProperties(title: "Signature", line1: "I verify the information I have entered and agree that my signature will be used on these documents.", imageName: "signature4.gif", showShadowCorner: false, textAlignment: .center)

        return [slide1,slide2,slide3,slide4]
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
                self.pageControl.center = CGPoint(x: self.scrollView.center.x, y:self.scrollView.frame.origin.y + self.scrollView.frame.size.height)
            }
        }
    }
    
    /*
     {"status":"uploaded","file_url":"https:\/\/stashfin-storage-dev.s3.ap-south-1.amazonaws.com\/webroot\/document\/signatures\/861319_2020-05-04-12-50-44.png?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=AKIAU2R6AAK3KDIFK5G7%2F20200504%2Fap-south-1%2Fs3%2Faws4_request&X-Amz-Date=20200504T072044Z&X-Amz-SignedHeaders=Host&X-Amz-Expires=3600&X-Amz-Signature=d3cdceb7852d2cd74bdf6879810348cc828f28e0c1a5b070af3fa370da816739","dcb_data":{"status":"success","data":{"status":"error","msg":""}},"nach_data":{"status":"error","msg":{"status":"error","msg":"Please fill Nach Bank name"}}}
     */
    
    private func uploadSignature(base64: String) {
        let param: [String: Any] = ["mode"          : "uploadCustomerSignature",
                                    "image"         : base64,
                                    "image_progess" : "90"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "uploaded" {
                    Webservices.shared().fetchLoginData { isSuccess in
                        if isSuccess {
                            CommonHandler.shared().navigationHandleBasedOnLoginData()
                        }
                    }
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

extension SignatureIntroVC: UIScrollViewDelegate {
    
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
        helpBtnView.isHidden = buttonView.isHidden
    }
    
    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        // if we are animating (triggered by clicking on the page control), we update the page control
        self.pageControl.updateCurrentPageDisplay()
    }
}

extension SignatureIntroVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        //capture photo of signature on white paper
        
        self.pManager = PhotoManager()
        self.pManager?.delegate = self
        self.pManager?.isCircularCropping = true
        self.pManager?.imageUsingCameraWith(vc: self)
    }
}

extension SignatureIntroVC: PhotoManagerDelegate {
    func didFinishPickingImage(image: UIImage) {
        if let base64 = image.base64() {
            self.uploadSignature(base64: base64)
        }
        else {
            CommonAlert.shared().showAlert(message: "Invalid image, please try again")
        }
    }
}
