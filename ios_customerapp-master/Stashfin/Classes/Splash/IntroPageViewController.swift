//
//  IntroPageViewController.swift
//  PageView
//
//  Created by Kethan on 24/03/22.
//

import UIKit

class IntroPageViewController: UIPageViewController, UIPageViewControllerDelegate, UIPageViewControllerDataSource {
    
    lazy var orderedViewControllers: [UIViewController] = {
        return [
//            self.newVc(identifier: "IntroCardPageViewController"),
//            self.newVc(identifier: "IntroCardPage2ViewController"),
            self.newVc(identifier: "IntroFlyingManPageViewController"),
            self.newVc(identifier: "IntroYogaGirlPageViewController"),
            self.newVc(identifier: "IntoPizzaPageViewController")
        ]
    }()

    private var model = IntroPageViewModel()
    private var timer: Timer?
    
    private var currentIndex: Int {
        guard let vc = viewControllers?.first else { return 0 }
        return orderedViewControllers.firstIndex(of: vc) ?? 0
    }

    private var pageControl = UIPageControl()

    override func viewDidLoad() {
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(invalidateTimer), name: NSNotification.Name("StopTimer"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(startTimer), name: NSNotification.Name("StartTimer"), object: nil)
        self.dataSource = self
        if let firstViewController = orderedViewControllers.first {
            setViewControllers([firstViewController], direction: .forward, animated: true, completion: nil)
        }
        self.delegate = self
        configurePageControl()
        configure()
        // Do any additional setup after loading the view.
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        startTimer()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        timer?.invalidate()
    }

    @objc func invalidateTimer() {
        timer?.invalidate()
    }

    @objc func startTimer() {
        timer = Timer.scheduledTimer(timeInterval: 4.0, target: self, selector: #selector(self.scrollAutomatically), userInfo: nil, repeats: false)
    }

    @objc func stopAndStartTimer() {
        invalidateTimer()
        startTimer()
    }

    func configurePageControl() {
        pageControl = UIPageControl(frame: CGRect(x: self.view.frame.width / 2 - 150, y: self.view.frame.height - 80, width: 300, height: 50))
        pageControl.numberOfPages = orderedViewControllers.count
        pageControl.currentPage = 0
        self.view.addSubview(pageControl)
    }
    
    @objc func scrollAutomatically() {
        
        if currentIndex + 1 >= orderedViewControllers.count {
            invalidateTimer()
            return
        }
        
        UserDefaults.standard.set(true, forKey: "isForward")
        UserDefaults.standard.synchronize()
        pageControl.currentPage = currentIndex + 1

        updatePageControlColors()

        let firstViewController = orderedViewControllers[pageControl.currentPage]
        setViewControllers([firstViewController], direction: .forward, animated: true, completion: nil)
        startTimer()
    }

    func newVc(identifier: String) -> UIViewController {
        return UIStoryboard(name: Storyboard.MAIN, bundle: nil).instantiateViewController(withIdentifier: identifier)
    }

    func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
        guard let vcIndex = orderedViewControllers.firstIndex(of: viewController) else { return nil }
        let prevIndex = vcIndex - 1

        guard prevIndex >= 0 else {
            return nil
        }
        guard orderedViewControllers.count > prevIndex else { return nil }
        UserDefaults.standard.set(false, forKey: "isForward")
        UserDefaults.standard.synchronize()
        return orderedViewControllers[prevIndex]
    }

    func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
        guard let vcIndex = orderedViewControllers.firstIndex(of: viewController) else { return nil }
        let nextindex = vcIndex + 1

        guard orderedViewControllers.count != nextindex else {
            return nil
        }
        guard orderedViewControllers.count > nextindex else { return nil }
        UserDefaults.standard.set(true, forKey: "isForward")
        UserDefaults.standard.synchronize()
        return orderedViewControllers[nextindex]
    }

    func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
        let pageVC = pageViewController.viewControllers![0]

        self.pageControl.currentPage = orderedViewControllers.firstIndex(of: pageVC) ?? 0
        updatePageControlColors()
        stopAndStartTimer()
    }
    
    private func updatePageControlColors() {
        //CASE - Uncomment when use IntroCardPageViewController, IntroCardPage2ViewController are added in orderedViewControllers
//        model.tintColor.value = (self.pageControl.currentPage > 1) ? .lightGray : .white
        model.selectedTintColor.value = (self.pageControl.currentPage > 1) ? .red : .orange
        model.hidePageControl.value = self.pageControl.currentPage == (orderedViewControllers.count - 1)
    }
}


private extension IntroPageViewController {
    func configure() {
        model.hidePageControl.bind(to: pageControl.reactive.isHidden)
        self.model.tintColor.bind(to: self) { me, val in
            me.pageControl.pageIndicatorTintColor = val
        }
        self.model.selectedTintColor.bind(to: self) { me, val in
            me.pageControl.currentPageIndicatorTintColor = val
            me.pageControl.tintColor = val
        }
    }
}
