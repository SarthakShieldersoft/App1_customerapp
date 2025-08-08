//
//  FloatingButton.swift
//  Stashfin
//
//  Created by Kethan on 10/03/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

extension UIButton {
    func alignVertical(spacing: CGFloat = 6.0) {
        guard let imageSize = self.imageView?.image?.size,
            let text = self.titleLabel?.text,
            let font = self.titleLabel?.font
            else { return }
        self.titleEdgeInsets = UIEdgeInsets(top: 0.0, left: -imageSize.width, bottom: -(imageSize.height + spacing), right: 0.0)
        let labelString = NSString(string: text)
        let titleSize = labelString.size(withAttributes: [NSAttributedString.Key.font: font])
        self.imageEdgeInsets = UIEdgeInsets(top: -(titleSize.height + spacing), left: 60 - (imageSize.width / 2.0), bottom: 0.0, right: 60 - (imageSize.width / 2.0))
        let edgeOffset = abs(titleSize.height - imageSize.height) / 2.0;
        self.contentEdgeInsets = UIEdgeInsets(top: edgeOffset, left: 0.0, bottom: edgeOffset, right: 0.0)
    }
}

class FloatingButtonController: UIViewController {

    private(set) var button: UIButton!
    private(set) var buttonView: UIView!

    required init?(coder aDecoder: NSCoder) {
        fatalError()
    }

    init() {
        super.init(nibName: nil, bundle: nil)
        window.windowLevel = UIWindow.Level(rawValue: CGFloat.greatestFiniteMagnitude)
        window.isHidden = false
        window.rootViewController = self
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardDidShow(note:)), name: UIResponder.keyboardDidShowNotification, object: nil)
    }

     let window = FloatingButtonWindow()

    override func loadView() {
        let view = UIView()

        let touchButtonView = UIView()
        touchButtonView.frame = CGRect(x: self.window.frame.width * 0.9, y: self.window.frame.height * 0.9, width: 40, height: 40)
        touchButtonView.backgroundColor = .red
        touchButtonView.clipsToBounds = true
        touchButtonView.layer.cornerRadius = 20
        touchButtonView.setShadow(radius: 20)

        let touchButton = UIButton()
        touchButton.frame = CGRect(x: 6, y: 6, width: 28, height: 28)
        touchButton.clipsToBounds = true
        touchButton.backgroundColor = .clear
        touchButton.imageView?.contentMode = .scaleAspectFit
        touchButton.contentMode = .center
        touchButton.setImage(UIImage(named: "call_me"), for: .normal)
//        touchButton.alignVertical(spacing: 2.0)
        touchButton.autoresizingMask = []
        touchButtonView.addSubview(touchButton)
        view.addSubview(touchButtonView)

        self.view = view
        self.button = touchButton
        self.buttonView = touchButtonView

        window.button = touchButton
        window.buttonView = touchButtonView

        let panner = UIPanGestureRecognizer()
        panner.addTarget(self, action: #selector(panDidFire(panner:)))
        buttonView.addGestureRecognizer(panner)

    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        snapButtonToSocket()
    }

    @objc func panDidFire(panner: UIPanGestureRecognizer) {
        let offset = panner.translation(in: view)
        panner.setTranslation(CGPoint.zero, in: view)
        var center = buttonView.center
        center.x += offset.x
        center.y += offset.y
        buttonView.center = center

        UIView.animate(withDuration: 0.3) {
            if self.buttonView.center.x < 10 {
                self.buttonView.center.x = self.buttonView.center.x + 30.0
            }
            if self.buttonView.center.x >= (self.window.bounds.maxX - 10.0) {
                self.buttonView.center.x = self.buttonView.center.x - 30.0
            }
            if self.buttonView.center.y < 40  {
                self.buttonView.center.y = self.buttonView.center.y + 50.0
            }
            if self.buttonView.center.y >= (self.window.bounds.maxY - 40.0) {
                self.buttonView.center.y = self.buttonView.center.y - 50.0
            }
        }
    }

    @objc func keyboardDidShow(note: NSNotification) {
        window.windowLevel = UIWindow.Level(rawValue: 0)
        window.windowLevel = UIWindow.Level(rawValue: CGFloat.greatestFiniteMagnitude)
    }

    private func snapButtonToSocket() {
        var bestSocket = CGPoint.zero
        var distanceToBestSocket = CGFloat.infinity
        let center = buttonView.center
        for socket in sockets {
            let distance = hypot(center.x - socket.x, center.y - socket.y)
            if distance < distanceToBestSocket {
                distanceToBestSocket = distance
                bestSocket = socket
            }
        }
        buttonView.center =  bestSocket
    }

    private var sockets: [CGPoint] {
        let buttonSize = button.bounds.size
        let rect = view.bounds.insetBy(dx: 50 + buttonSize.width / 2, dy: 30 + buttonSize.height / 2)
        let sockets: [CGPoint] = [
            CGPoint(x: rect.maxX, y: rect.maxY),
//            CGPoint(x: rect.minX, y: rect.maxY),
//            CGPoint(x: rect.maxX, y: rect.minY),
//            CGPoint(x: rect.maxX, y: rect.maxY),
//            CGPoint(x: rect.midX, y: rect.midY),
//            CGPoint(x: 0, y: rect.minY),
//            CGPoint(x: 0, y: rect.maxY),
//            CGPoint(x: rect.minX, y: 0),
//            CGPoint(x: rect.maxX, y: 0)
            ]
        return sockets
    }
}

 class FloatingButtonWindow: UIWindow {

    var button: UIButton?
    var buttonView: UIView?

    init() {
        super.init(frame: UIScreen.main.bounds)
        backgroundColor = nil
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

     override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        guard let button = buttonView else { return false }
        let buttonPoint = convert(point, to: buttonView)
        return button.point(inside: buttonPoint, with: event)
    }
}

