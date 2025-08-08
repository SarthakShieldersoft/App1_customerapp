//
//  ImageExtension.swift
//  Stashfin
//
//  Created by Mac on 21/02/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import Foundation
import UIKit

extension UIView {
    class func fromNib<T: UIView>() -> T {
        return Bundle.main.loadNibNamed(String(describing: T.self), owner: nil, options: nil)![0] as! T
    }
    
    func round(corners: UIRectCorner, cornerRadius: Double) {
        
        let size = CGSize(width: cornerRadius, height: cornerRadius)
        let bezierPath = UIBezierPath(roundedRect: self.bounds, byRoundingCorners: corners, cornerRadii: size)
        let shapeLayer = CAShapeLayer()
        shapeLayer.frame = self.bounds
        shapeLayer.path = bezierPath.cgPath
        self.layer.mask = shapeLayer
    }
    
    func fixInView(_ container: UIView!) -> Void {
        self.translatesAutoresizingMaskIntoConstraints = false
        self.frame = container.frame
        container.addSubview(self)
        NSLayoutConstraint(item: self, attribute: .leading, relatedBy: .equal, toItem: container, attribute: .leading, multiplier: 1.0, constant: 0).isActive = true
        NSLayoutConstraint(item: self, attribute: .trailing, relatedBy: .equal, toItem: container, attribute: .trailing, multiplier: 1.0, constant: 0).isActive = true
        NSLayoutConstraint(item: self, attribute: .top, relatedBy: .equal, toItem: container, attribute: .top, multiplier: 1.0, constant: 0).isActive = true
        NSLayoutConstraint(item: self, attribute: .bottom, relatedBy: .equal, toItem: container, attribute: .bottom, multiplier: 1.0, constant: 0).isActive = true
    }
    
    func fadeInOut(duration: TimeInterval = 0.45, alpha: CGFloat) {
        UIView.animate(withDuration: duration, animations: {
            self.alpha = alpha
        })
    }
    
    //Shadow and corner radius does not work together as masksToBounds is false for shadow and true for corner radius. So keep two view with one for radius and other for shadow - https://medium.com/bytes-of-bits/swift-tips-adding-rounded-corners-and-shadows-to-a-uiview-691f67b83e4a
    //Check implementation in MyCashbackView
    func setShadow(radius : CGFloat = 5) {
        self.layer.masksToBounds = false
        self.layer.shadowColor = UIColor.black.cgColor
        self.layer.shadowOpacity = 0.5
        self.layer.shadowRadius = radius
        self.layer.shadowOffset = CGSize(width: 0.0, height: 1.0)
    }
    
    func setCornerRadius(radius: CGFloat = 5.0) {
        self.layer.masksToBounds = true
        self.layer.cornerRadius = radius
    }
    
    func setMainViewProperties(borderColor: UIColor = Color.DARK_RED) {
        self.setCornerRadius(radius: 15)
        self.layer.borderWidth = 1
        self.layer.borderColor = borderColor.cgColor
    }
    
    func setTextFieldViewProperties(autoCapitalize: Bool = false) {
        self.setMainViewProperties()
        
        let tf = self.viewWithTag(100) as? UITextField
        tf?.font = CustomFont.shared().GETFONT_REGULAR(19)
        tf?.autocorrectionType = .no
        
        if autoCapitalize {
            tf?.autocapitalizationType = .allCharacters
        }
    }
    
    func removeAllConstraints() {
        var _superview = self.superview
        
        while let superview = _superview {
            for constraint in superview.constraints {
                
                if let first = constraint.firstItem as? UIView, first == self {
                    superview.removeConstraint(constraint)
                }
                
                if let second = constraint.secondItem as? UIView, second == self {
                    superview.removeConstraint(constraint)
                }
            }
            
            _superview = superview.superview
        }
        
        self.removeConstraints(self.constraints)
        self.translatesAutoresizingMaskIntoConstraints = true
    }
    
    func setBackgroundImage(imageName: String) {
        let backgroundImage = UIImageView(frame: self.bounds)
        backgroundImage.autoresizingMask = [.flexibleHeight, .flexibleWidth] // In case if view frames increases
        backgroundImage.image = UIImage(named: imageName)
        backgroundImage.contentMode = .scaleAspectFill
        
        self.insertSubview(backgroundImage, at: 0)
    }
    
    func addVerticalGradient(colorArray: [UIColor]) {
        let gradient = CAGradientLayer()
        gradient.type = .axial
        gradient.colors = colorArray.map({ $0.cgColor })
        gradient.startPoint = CGPoint(x: 1, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.locations = [0, 1]
        gradient.frame = self.bounds
        self.layer.addSublayer(gradient)
    }
    @discardableResult
    func addLineDashedStroke(pattern: [NSNumber]?, radius: CGFloat, color: CGColor) -> CALayer {
        let borderLayer = CAShapeLayer()
        borderLayer.strokeColor = color
        borderLayer.lineDashPattern = pattern
        borderLayer.frame = bounds
        borderLayer.fillColor = nil
        borderLayer.path = UIBezierPath(roundedRect: bounds, byRoundingCorners: .allCorners, cornerRadii: CGSize(width: radius, height: radius)).cgPath
        layer.addSublayer(borderLayer)
        return borderLayer
    }
    func addTopBorderWithColor(color: UIColor, width: CGFloat) {
        let border = CALayer()
        border.backgroundColor = color.cgColor
        border.frame = CGRect(x: 0, y: 0, width: self.frame.size.width, height: width)
        self.layer.addSublayer(border)
    }
    func addRightBorderWithColor(color: UIColor, width: CGFloat) {
        let border = CALayer()
        border.backgroundColor = color.cgColor
        border.frame = CGRect(x: self.frame.size.width - width, y: 0, width: width, height: self.frame.size.height)
        self.layer.addSublayer(border)
    }
    func addBottomBorderWithColor(color: UIColor, width: CGFloat) {
        let border = CALayer()
        border.backgroundColor = color.cgColor
        border.frame = CGRect(x: 0, y: self.frame.size.height - width, width: self.frame.size.width, height: width)
        self.layer.addSublayer(border)
    }
    func addLeftBorderWithColor(color: UIColor, width: CGFloat) {
        let border = CALayer()
        border.backgroundColor = color.cgColor
        border.frame = CGRect(x: 0, y: 0, width: width, height: self.frame.size.height)
        self.layer.addSublayer(border)
    }
    
    public func addViewBorder(borderColor:CGColor,borderWith:CGFloat,borderCornerRadius:CGFloat){
        self.layer.borderWidth = borderWith
        self.layer.borderColor = borderColor
        self.layer.cornerRadius = borderCornerRadius
    }
    
    public func addDashedBorder(radius : CGFloat = 10, fillcolor : CGColor = UIColor.clear.cgColor, strokeColor : CGColor = UIColor.gray.cgColor) {
        let color = strokeColor
        let shapeLayer:CAShapeLayer = CAShapeLayer()
        let frameSize = self.frame.size
        let shapeRect = CGRect(x: 0, y: 0, width: frameSize.width, height: frameSize.height)
        shapeLayer.bounds = shapeRect
        shapeLayer.position = CGPoint(x: frameSize.width/2, y: frameSize.height/2)
        shapeLayer.fillColor = fillcolor
        shapeLayer.strokeColor = color
        shapeLayer.lineWidth = 1
        shapeLayer.lineJoin = CAShapeLayerLineJoin.round
        shapeLayer.lineDashPattern = [6,3]
        shapeLayer.path = UIBezierPath(roundedRect: shapeRect, cornerRadius: radius).cgPath
        self.layer.addSublayer(shapeLayer)
    }
}

extension UIScrollView {
    func scrollToBottom(animated: Bool) {
        if self.contentSize.height < self.bounds.size.height { return }
        let bottomOffset = CGPoint(x: 0, y: self.contentSize.height - self.bounds.size.height)
        self.setContentOffset(bottomOffset, animated: animated)
    }
    
    func scrollToTop(animated: Bool) {
        if self.contentSize.height < self.bounds.size.height { return }
        let topOffset = CGPoint(x: 0, y: -contentInset.top)
        self.setContentOffset(topOffset, animated: animated)
    }
    
}

extension UISearchBar {
    
    func setProperties() {
        let textFieldInsideUISearchBar = self.value(forKey: "searchField") as? UITextField
        textFieldInsideUISearchBar?.font = CustomFont.shared().GETFONT_REGULAR(18)
        //textFieldInsideUISearchBar?.leftViewMode = .never
        
        let textFieldInsideUISearchBarLabel = textFieldInsideUISearchBar!.value(forKey: "placeholderLabel") as? UILabel
        textFieldInsideUISearchBarLabel?.font = CustomFont.shared().GETFONT_REGULAR(17)
    }
}

class NonSelectableLinkTextView: UITextView {
    
    //HIGHLIGHTS -
    //compatible with isEditable
    //Allow scrolling if provided
    //Allow Local Links - To show CustomPopupView
    //Allow External Links - To Open in browser
    //Text selection is disabled
    //Text will be non editable
    
    func centerText() {
        self.textAlignment = .center
        let fittingSize = CGSize(width: bounds.width, height: CGFloat.greatestFiniteMagnitude)
        let size = sizeThatFits(fittingSize)
        let topOffset = (bounds.size.height - size.height * zoomScale) / 2
        let positiveTopOffset = max(1, topOffset)
        contentOffset.y = -positiveTopOffset
    }
    
    func setProperties(attributedText: NSAttributedString?) {
        self.isSelectable = true //For links selection we need to set it yes
        self.isEditable = false //To disable editing
        self.attributedText = attributedText
    }
    
    //To disable text selection
    override public var selectedTextRange: UITextRange? {
        get {
            return nil
        }
        set { }
    }
    
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if gestureRecognizer is UIPanGestureRecognizer {
            // required for compatibility with isScrollEnabled
            return super.gestureRecognizerShouldBegin(gestureRecognizer)
        }
        
        if let tapGestureRecognizer = gestureRecognizer as? UITapGestureRecognizer,
           tapGestureRecognizer.numberOfTapsRequired == 1 {
            // required for compatibility with links
            return super.gestureRecognizerShouldBegin(gestureRecognizer)
        }
        
        // allowing smallDelayRecognizer for links
        if let longPressGestureRecognizer = gestureRecognizer as? UILongPressGestureRecognizer,
           // comparison value is used to distinguish between 0.12 (smallDelayRecognizer) and 0.5 (textSelectionForce and textLoupe)
           longPressGestureRecognizer.minimumPressDuration < 0.325 {
            return super.gestureRecognizerShouldBegin(gestureRecognizer)
        }
        
        // preventing selection from loupe/magnifier (_UITextSelectionForceGesture), multi tap, tap and a half, etc.
        gestureRecognizer.isEnabled = false
        return false
    }
    
}

extension UITextView {
    
    func setRemarksTextView() {
        self.textColor = .darkGray
        self.font = CustomFont.shared().GETFONT_REGULAR(20)
    }
}

extension UIButton {
    
    func setUnderline(color: UIColor = Color.DARK_RED, font: UIFont = CustomFont.shared().GETFONT_SEMI_BOLD(18)) {
        let attributedStringNormal = NSAttributedString(string: self.title(for: .normal) ?? "", attributes:[
            .foregroundColor    : color,
            .underlineStyle     : 1.0,
            .font               : font
        ])
        
        let attributedStringSelected = NSAttributedString(string: self.title(for: .selected) ?? "", attributes:[
            .foregroundColor    : color,
            .underlineStyle     : 1.0,
            .font               : font
        ])
        self.setAttributedTitle(attributedStringNormal, for: .normal)
        self.setAttributedTitle(attributedStringSelected, for: .selected)
        self.layer.masksToBounds = true
    }
    
    func setPlusRoundButtonProperties() {
        self.layer.cornerRadius = 28
        self.backgroundColor = Color.DARK_RED
        self.titleLabel?.font = CustomFont.shared().GETFONT_SEMI_BOLD(48)
        self.titleLabel?.textAlignment = .center
        self.setButtonShadow()
    }
    
    func setButtonShadow() {
        self.layer.shadowColor = UIColor.black.cgColor
        self.layer.shadowOpacity = 0.5
        self.layer.shadowRadius = 3
        self.layer.shadowOffset = CGSize(width: 0.0, height: 1.0)
    }
    
    func setEnableDisableButtonColor(isEnable: Bool) {
        self.isEnabled = isEnable
        self.backgroundColor = isEnabled ? Color.DARK_RED : .gray
    }
    
    func setCheckboxProperties(title: String = "", titleSelected: String? = nil, isSelected: Bool = false) {
        self.setImage(UIImage(named: "checkoff"), for: .normal)
        self.setImage(UIImage(named: "check"), for: .selected)
        self.isSelected = isSelected
        
        if !title.isEmpty {
            self.setTitleColor(.darkGray, for: .normal)
            self.setTitleColor(Color.DARK_RED, for: .selected)
            self.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(17)
            self.titleLabel?.numberOfLines = 0
            self.titleLabel?.lineBreakMode = .byWordWrapping
            self.titleEdgeInsets = UIEdgeInsets(top: 0, left: 15, bottom: 0, right: 0)
            self.setTitle(title, for: .normal)
            
            if let titleSelected = titleSelected {
                self.setTitle(titleSelected, for: .selected)
            }
            else {
                self.setTitle(title, for: .selected)
            }
        }
    }
    
    func setRoundTabButtonProperties(isLeftRound: Bool, title: String) {
        self.setTitle(title, for: .normal)
        self.round(corners: isLeftRound ? [.bottomLeft, .topLeft] : [.bottomRight, .topRight], cornerRadius: Double(self.frame.size.height/2))
        self.backgroundColor = self.isSelected ? Color.DARK_RED : .white
        self.titleLabel?.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        self.setTitleColor(Color.DARK_RED, for: .normal)
        self.setTitleColor(.white, for: .selected)
    }
    
    func onChangeTabSelection() {
        self.isSelected = !self.isSelected
        self.backgroundColor = self.isSelected ? Color.DARK_RED : .white
    }
    
    func setRoundButtonProperties(isEnabled: Bool = true, buttonBGColor: UIColor = Color.DARK_RED) {
        self.setCornerRadius(radius: 15)
        self.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(18)
        self.setTitleColor(.white, for: .normal)
        self.backgroundColor = isEnabled ? buttonBGColor : .lightGray
        self.isEnabled = isEnabled
    }
    
    func setBackButtonProperties() {
        self.setCornerRadius(radius: 15)
        self.layer.borderWidth = 1
        self.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(18)
        self.setTitleColor(Color.DARK_RED, for: .normal)
        self.layer.borderColor = Color.DARK_RED.cgColor
        self.backgroundColor = .white
    }
    
    func setButtonTextAndRightIcon(title: String, image: String) {
        self.setTitle(title, for: .normal)
        self.setImage(UIImage(named: image), for: .normal)
        self.titleLabel?.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        self.setTitleColor(.black, for: .normal)
        self.semanticContentAttribute = .forceRightToLeft
    }
    
    func leftImage(image: UIImage, renderMode: UIImage.RenderingMode) {
        
        self.setImage(image.withRenderingMode(renderMode), for: .normal)
        guard let imageViewWidth = self.imageView?.frame.width else{return}
        guard let titleLabelWidth = self.titleLabel?.intrinsicContentSize.width else{return}
        self.contentHorizontalAlignment = .left
        let imageLeft = 40 - imageViewWidth / 2
        let titleLeft = (bounds.width - titleLabelWidth) / 2 - imageViewWidth
        imageEdgeInsets = UIEdgeInsets(top: 0.0, left: imageLeft, bottom: 0.0, right: 0.0)
        titleEdgeInsets = UIEdgeInsets(top: 0.0, left: titleLeft , bottom: 0.0, right: 0.0)
    }
    
    func rightImage(image: UIImage, renderMode: UIImage.RenderingMode){
        self.setImage(image.withRenderingMode(renderMode), for: .normal)
        self.imageEdgeInsets = UIEdgeInsets(top: 0, left:image.size.width / 2, bottom: 0, right: 0)
        self.contentHorizontalAlignment = .right
        self.imageView?.contentMode = .scaleAspectFit
    }
    
    func setLOVSelectedText(line1: String, line2: String) {
        self.setAttributedTitle(NSMutableAttributedString().getLOVAttributedText(line1: line1, line2: line2), for: .normal)
    }
    
    func setAlignmentOfButton(isTab: Bool) {
        // the space between the image and text
        var spacing: CGFloat = 2.0
        if !isTab {
            spacing = 10.0
        }
        
        // lower the text and push it left so it appears centered below the image
        let imageSize = self.imageView?.image?.size
        self.titleEdgeInsets = UIEdgeInsets(top: 0.0, left: -(imageSize?.width ?? 0.0), bottom: -((imageSize?.height ?? 0.0) + spacing), right: 0.0)
        
        // raise the image and push it right so it appears centered above the text
        var titleSize: CGSize? = nil
        if let font = self.titleLabel?.font {
            titleSize = self.titleLabel?.text?.size(withAttributes: [
                NSAttributedString.Key.font: font
            ])
        }
        self.imageEdgeInsets = UIEdgeInsets(top: -((titleSize?.height ?? 0.0) + spacing), left: 0.0, bottom: 0.0, right: -(titleSize?.width ?? 0.0))
    }
    
    func centerImageAndButton() {
        
        let imageSize = self.imageView?.frame.size
        let titleSize = self.titleLabel?.frame.size
        let spacing: CGFloat = 10.0
        
        let totalHeight = ((imageSize?.height ?? 0.00) + (titleSize?.height ?? 0.0) + spacing)
        
        self.imageEdgeInsets = UIEdgeInsets(top: -(totalHeight - (imageSize?.height ?? 0.0) - spacing), left: ((imageSize?.width ?? 0.0) / 2 + spacing), bottom: 0.0, right: -(titleSize?.width ?? 0.0))
        
        self.titleEdgeInsets = UIEdgeInsets(top: 0.0, left: -(imageSize?.width ?? 0.0), bottom: -(totalHeight - (titleSize?.height ?? 0.0)), right: 0.0)
    }    
}

extension UILabel {
    
    func setMultiSelectLOVLabelProperties() {
        self.textColor = .darkGray
        self.font = CustomFont.shared().GETFONT_REGULAR(20)
    }
    
    func setRemarks(title: String) {
        self.text = title
        self.textColor = .darkGray
        self.font = CustomFont.shared().GETFONT_REGULAR(15)
    }
    
    func resetSingleSelectLOV(line1: String) {
        let line2 = "Select"
        self.attributedText = attributedString(from: "\(line1)\n\(line2)",
                                               range2: NSMakeRange(line1.count, line2.count+1),
                                               line1Color: .darkGray,
                                               line2Color: .lightGray,
                                               line1Font: CustomFont.shared().GETFONT_REGULAR(15),
                                               line2Font: CustomFont.shared().GETFONT_REGULAR(20))
    }
    
    func setSingleSelectLOV(line1: String, line2: String) {
        self.attributedText = attributedString(from: "\(line1)\n\(line2)",
                                               range2: NSMakeRange(line1.count, line2.count+1),
                                               line1Color: .darkGray,
                                               line2Color: .darkGray,
                                               line1Font: CustomFont.shared().GETFONT_REGULAR(15),
                                               line2Font: CustomFont.shared().GETFONT_REGULAR(20))
    }
    
    func setLOVSelectedText(line1: String, line2: String) {
        self.attributedText = NSMutableAttributedString().getLOVAttributedText(line1: line1, line2: line2)
    }
    
    private func attributedString(from string: String, range2: NSRange?, line1Color: UIColor, line2Color: UIColor, line1Font: UIFont, line2Font: UIFont) -> NSAttributedString {
        
        let attrs1: [NSAttributedString.Key: Any] = [.font: line1Font, .foregroundColor: line1Color]
        let attrs2: [NSAttributedString.Key: Any] = [.font: line2Font, .foregroundColor: line2Color]
        
        let attrStr = NSMutableAttributedString(string: string, attributes: attrs1)
        if let range = range2 {
            attrStr.setAttributes(attrs2, range: range)
        }
        return attrStr
    }
}

extension EdgeInsetLabel {
    
    func setEdgeInsets() {
        self.leftTextInset = 5
        self.rightTextInset = 5
        self.topTextInset = 2
        self.bottomTextInset = 2
    }
    
    func setStatusLabelProperties(borderColor: UIColor) {
        self.setEdgeInsets()
        self.setCornerRadius()
        self.textColor = .darkGray
        self.layer.borderWidth = 1
        self.layer.borderColor = borderColor.cgColor
        self.backgroundColor = borderColor.withAlphaComponent(0.1)
        self.font = CustomFont.shared().GETFONT_REGULAR(16)
    }
    
    func removeStatusLabelProperties() {
        self.leftTextInset = 0
        self.rightTextInset = 0
        self.topTextInset = 0
        self.bottomTextInset = 0
        self.layer.borderWidth = 0
        self.layer.borderColor = UIColor.clear.cgColor
        self.backgroundColor = .clear
    }
}

extension UITableViewCell {
    func separator(hide: Bool) {
        separatorInset.left = hide ? bounds.size.width : 0
    }
}

extension UITableView {
    
    func scrollToBottom(){
        
        DispatchQueue.main.async {
            let indexPath = IndexPath(row: self.numberOfRows(inSection:  self.numberOfSections-1) - 1,
                                      section: self.numberOfSections - 1)
            self.scrollToRow(at: indexPath, at: .bottom, animated: false)
        }
    }
    
    func scrollToTop() {
        
        DispatchQueue.main.async {
            let indexPath = IndexPath(row: 0, section: 0)
            self.scrollToRow(at: indexPath, at: .top, animated: false)
        }
    }
}

extension Data {
    
    func base64() -> String {
        return "data:application/pdf;base64," + self.base64EncodedString()
    }
}

extension UIImage {
    
    func changeImageColor(imageName: String, newColor: UIColor) -> UIImage {
        if #available(iOS 13.0, *) {
            return UIImage(named: imageName)?.withTintColor(newColor, renderingMode: .alwaysOriginal) ?? UIImage(named: imageName)!
        }
        else {
            // Fallback on earlier versions
            UIGraphicsBeginImageContextWithOptions(size, false, scale)
            // 1
            let drawRect = CGRect(x: 0,y: 0,width: size.width,height: size.height)
            // 2
            newColor.setFill()
            UIRectFill(drawRect)
            // 3
            draw(in: drawRect, blendMode: .destinationIn, alpha: 1)
            
            let tintedImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            return tintedImage!
        }
    }
    
    func fixOrientation() -> UIImage {
        
        // No-op if the orientation is already correct
        if ( self.imageOrientation == UIImage.Orientation.up ) {
            return self;
        }
        
        // We need to calculate the proper transformation to make the image upright.
        // We do it in 2 steps: Rotate if Left/Right/Down, and then flip if Mirrored.
        var transform: CGAffineTransform = CGAffineTransform.identity
        
        if ( self.imageOrientation == UIImage.Orientation.down || self.imageOrientation == UIImage.Orientation.downMirrored ) {
            transform = transform.translatedBy(x: self.size.width, y: self.size.height)
            transform = transform.rotated(by: CGFloat(Double.pi))
        }
        
        if ( self.imageOrientation == UIImage.Orientation.left || self.imageOrientation == UIImage.Orientation.leftMirrored ) {
            transform = transform.translatedBy(x: self.size.width, y: 0)
            transform = transform.rotated(by: CGFloat(Double.pi / 2.0))
        }
        
        if ( self.imageOrientation == UIImage.Orientation.right || self.imageOrientation == UIImage.Orientation.rightMirrored ) {
            transform = transform.translatedBy(x: 0, y: self.size.height);
            transform = transform.rotated(by: CGFloat(-Double.pi / 2.0));
        }
        
        if ( self.imageOrientation == UIImage.Orientation.upMirrored || self.imageOrientation == UIImage.Orientation.downMirrored ) {
            transform = transform.translatedBy(x: self.size.width, y: 0)
            transform = transform.scaledBy(x: -1, y: 1)
        }
        
        if ( self.imageOrientation == UIImage.Orientation.leftMirrored || self.imageOrientation == UIImage.Orientation.rightMirrored ) {
            transform = transform.translatedBy(x: self.size.height, y: 0);
            transform = transform.scaledBy(x: -1, y: 1);
        }
        
        // Now we draw the underlying CGImage into a new context, applying the transform
        // calculated above.
        let ctx: CGContext = CGContext(data: nil, width: Int(self.size.width), height: Int(self.size.height),
                                       bitsPerComponent: self.cgImage!.bitsPerComponent, bytesPerRow: 0,
                                       space: self.cgImage!.colorSpace!,
                                       bitmapInfo: self.cgImage!.bitmapInfo.rawValue)!;
        
        ctx.concatenate(transform)
        
        if ( self.imageOrientation == UIImage.Orientation.left ||
             self.imageOrientation == UIImage.Orientation.leftMirrored ||
             self.imageOrientation == UIImage.Orientation.right ||
             self.imageOrientation == UIImage.Orientation.rightMirrored ) {
            ctx.draw(self.cgImage!, in: CGRect(x: 0,y: 0,width: self.size.height,height: self.size.width))
        } else {
            ctx.draw(self.cgImage!, in: CGRect(x: 0,y: 0,width: self.size.width,height: self.size.height))
        }
        
        // And now we just create a new UIImage from the drawing context and return it
        return UIImage(cgImage: ctx.makeImage()!)
    }
    
    func base64() -> String? {
        let imageData = self.jpegData(compressionQuality: 0.6)
        
        if let img = imageData?.base64EncodedString(){
            return "data:image/jpeg;base64,"+img
        }
        
        return nil
    }
    
    func maskWithColor(color: UIColor) -> UIImage? {
        let maskImage = cgImage!
        
        let width = size.width
        let height = size.height
        let bounds = CGRect(x: 0, y: 0, width: width, height: height)
        
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
        let context = CGContext(data: nil, width: Int(width), height: Int(height), bitsPerComponent: 8, bytesPerRow: 0, space: colorSpace, bitmapInfo: bitmapInfo.rawValue)!
        
        context.clip(to: bounds, mask: maskImage)
        context.setFillColor(color.cgColor)
        context.fill(bounds)
        
        if let cgImage = context.makeImage() {
            let coloredImage = UIImage(cgImage: cgImage)
            return coloredImage
        } else {
            return self
        }
    }
}

extension UIImageView {
    
    func setCircleImageProperty() {
        
        self.clipsToBounds = true
        self.layer.cornerRadius = self.frame.height / 2
    }
}

extension UITextField {
    
    func setTextFieldProperties() {
        self.setCornerRadius()
        self.layer.borderWidth = 1
        self.layer.borderColor = UIColor.lightGray.cgColor
        self.font = CustomFont.shared().GETFONT_REGULAR(19)
        
        // Padding
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 8, height: self.frame.size.height))
        self.leftView = paddingView
        self.leftViewMode = .always
    }
    
    func disableDoubleSpacePeriodIssue(shouldChangeCharactersRange range: NSRange, replacementString string: String) -> Bool {
        
        //issue - when user enter text and double tap space period appended automatically while for some case like alphanumeric etc. where dot is not allowed.
        
        //Ensure we're not at the start of the text field and we are inserting text
        if range.location > 0 && string.count > 0 {
            let whitespace = CharacterSet.whitespaces
            //get list of whitespace characters
            
            let start = string.unicodeScalars.startIndex
            if let textFieldText = self.text {
                let location = textFieldText.unicodeScalars.index(textFieldText.unicodeScalars.startIndex, offsetBy: range.location - 1)
                
                //Check if a space follows a space
                if whitespace.contains(string.unicodeScalars[start]) && whitespace.contains(textFieldText.unicodeScalars[location]){
                    
                    //Manually replace the space with your own space, programmatically
                    self.text = (textFieldText as NSString?)?.replacingCharacters(in: range, with: " ")
                    
                    if let pos = self.position(from: self.beginningOfDocument, offset: range.location + 1)
                    {
                        //Make sure you update the text caret to reflect the programmatic change to the text view
                        self.selectedTextRange = self.textRange(from: pos, to: pos)
                        
                        //Replace Double space with single space as to restrict user from entering multiple spaces
                        self.text = textFieldText.replacingOccurrences(of: "  ", with: " ")
                        
                        //Tell UIKit not to insert its space, because you've just inserted your own
                        return false
                    }
                }
            }
        }
        
        return true
    }
    
    func addBottomBorder() {
        let bottomLine = CALayer()
        bottomLine.frame = CGRect(x: 0, y: self.frame.size.height - 1, width: self.frame.size.width, height: 1)
        bottomLine.backgroundColor = UIColor.gray.cgColor
        borderStyle = .none
        layer.addSublayer(bottomLine)
    }
}

extension NSLayoutConstraint {
    
    func changeMultiplier(multiplier: CGFloat) -> NSLayoutConstraint {
        let newConstraint = NSLayoutConstraint(
            item: firstItem as Any,
            attribute: firstAttribute,
            relatedBy: relation,
            toItem: secondItem,
            attribute: secondAttribute,
            multiplier: multiplier,
            constant: constant)
        newConstraint.priority = priority
        
        NSLayoutConstraint.deactivate([self])
        NSLayoutConstraint.activate([newConstraint])
        
        return newConstraint
    }
    
}

extension UIStackView {
    
    func removeAllSubviews() {
        self.arrangedSubviews.forEach { $0.removeFromSuperview() }
    }
}

final class ContentSizedTableView: UITableView {
    override var contentSize:CGSize {
        didSet {
            invalidateIntrinsicContentSize()
        }
    }
    
    override var intrinsicContentSize: CGSize {
        layoutIfNeeded()
        return CGSize(width: UIView.noIntrinsicMetric, height: contentSize.height)
    }
}

extension Array where Element: Hashable {
    var distinctElements: Array {
        var array = Array()
        var added = Set<Element>()
        for elem in self {
            if !added.contains(elem) {
                array.append(elem)
                added.insert(elem)
            }
        }
        return array
    }
}

extension UIApplication {
    static var appVersion: String? {
        return Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
    }
}

extension UIDevice {
    
    static let modelName: String = {
        var systemInfo = utsname()
        uname(&systemInfo)
        let machineMirror = Mirror(reflecting: systemInfo.machine)
        let identifier = machineMirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }
        
        func mapToDevice(identifier: String) -> String { // swiftlint:disable:this cyclomatic_complexity
#if os(iOS)
            switch identifier {
            case "iPod5,1":                                 return "iPod touch (5th generation)"
            case "iPod7,1":                                 return "iPod touch (6th generation)"
            case "iPod9,1":                                 return "iPod touch (7th generation)"
            case "iPhone3,1", "iPhone3,2", "iPhone3,3":     return "iPhone 4"
            case "iPhone4,1":                               return "iPhone 4s"
            case "iPhone5,1", "iPhone5,2":                  return "iPhone 5"
            case "iPhone5,3", "iPhone5,4":                  return "iPhone 5c"
            case "iPhone6,1", "iPhone6,2":                  return "iPhone 5s"
            case "iPhone7,2":                               return "iPhone 6"
            case "iPhone7,1":                               return "iPhone 6 Plus"
            case "iPhone8,1":                               return "iPhone 6s"
            case "iPhone8,2":                               return "iPhone 6s Plus"
            case "iPhone8,4":                               return "iPhone SE"
            case "iPhone9,1", "iPhone9,3":                  return "iPhone 7"
            case "iPhone9,2", "iPhone9,4":                  return "iPhone 7 Plus"
            case "iPhone10,1", "iPhone10,4":                return "iPhone 8"
            case "iPhone10,2", "iPhone10,5":                return "iPhone 8 Plus"
            case "iPhone10,3", "iPhone10,6":                return "iPhone X"
            case "iPhone11,2":                              return "iPhone XS"
            case "iPhone11,4", "iPhone11,6":                return "iPhone XS Max"
            case "iPhone11,8":                              return "iPhone XR"
            case "iPhone12,1":                              return "iPhone 11"
            case "iPhone12,3":                              return "iPhone 11 Pro"
            case "iPhone12,5":                              return "iPhone 11 Pro Max"
            case "iPhone12,8":                              return "iPhone SE (2nd generation)"
            case "iPad2,1", "iPad2,2", "iPad2,3", "iPad2,4":return "iPad 2"
            case "iPad3,1", "iPad3,2", "iPad3,3":           return "iPad (3rd generation)"
            case "iPad3,4", "iPad3,5", "iPad3,6":           return "iPad (4th generation)"
            case "iPad6,11", "iPad6,12":                    return "iPad (5th generation)"
            case "iPad7,5", "iPad7,6":                      return "iPad (6th generation)"
            case "iPad7,11", "iPad7,12":                    return "iPad (7th generation)"
            case "iPad4,1", "iPad4,2", "iPad4,3":           return "iPad Air"
            case "iPad5,3", "iPad5,4":                      return "iPad Air 2"
            case "iPad11,4", "iPad11,5":                    return "iPad Air (3rd generation)"
            case "iPad2,5", "iPad2,6", "iPad2,7":           return "iPad mini"
            case "iPad4,4", "iPad4,5", "iPad4,6":           return "iPad mini 2"
            case "iPad4,7", "iPad4,8", "iPad4,9":           return "iPad mini 3"
            case "iPad5,1", "iPad5,2":                      return "iPad mini 4"
            case "iPad11,1", "iPad11,2":                    return "iPad mini (5th generation)"
            case "iPad6,3", "iPad6,4":                      return "iPad Pro (9.7-inch)"
            case "iPad7,3", "iPad7,4":                      return "iPad Pro (10.5-inch)"
            case "iPad8,1", "iPad8,2", "iPad8,3", "iPad8,4":return "iPad Pro (11-inch) (1st generation)"
            case "iPad8,9", "iPad8,10":                     return "iPad Pro (11-inch) (2nd generation)"
            case "iPad6,7", "iPad6,8":                      return "iPad Pro (12.9-inch) (1st generation)"
            case "iPad7,1", "iPad7,2":                      return "iPad Pro (12.9-inch) (2nd generation)"
            case "iPad8,5", "iPad8,6", "iPad8,7", "iPad8,8":return "iPad Pro (12.9-inch) (3rd generation)"
            case "iPad8,11", "iPad8,12":                    return "iPad Pro (12.9-inch) (4th generation)"
            case "AppleTV5,3":                              return "Apple TV"
            case "AppleTV6,2":                              return "Apple TV 4K"
            case "AudioAccessory1,1":                       return "HomePod"
            case "i386", "x86_64":                          return "Simulator \(mapToDevice(identifier: ProcessInfo().environment["SIMULATOR_MODEL_IDENTIFIER"] ?? "iOS"))"
            default:                                        return identifier
            }
#elseif os(tvOS)
            switch identifier {
            case "AppleTV5,3": return "Apple TV 4"
            case "AppleTV6,2": return "Apple TV 4K"
            case "i386", "x86_64": return "Simulator \(mapToDevice(identifier: ProcessInfo().environment["SIMULATOR_MODEL_IDENTIFIER"] ?? "tvOS"))"
            default: return identifier
            }
#endif
        }
        
        return mapToDevice(identifier: identifier)
    }()
}

extension UIColor {
    static func hexStringToUIColor(hex:String) -> UIColor {
        var cString:String = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        
        if (cString.hasPrefix("#")) {
            cString.remove(at: cString.startIndex)
        }
        
        if ((cString.count) != 6) {
            return UIColor.gray
        }
        
        var rgbValue:UInt64 = 0
        Scanner(string: cString).scanHexInt64(&rgbValue)
        
        return UIColor(
            red: CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0,
            green: CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0,
            blue: CGFloat(rgbValue & 0x0000FF) / 255.0,
            alpha: CGFloat(1.0)
        )
    }
}

extension UIStackView {
    
    func removeFully(view: UIView) {
        removeArrangedSubview(view)
        view.isHidden = true
    }
    
    func removeFullyAllArrangedSubviews() {
        arrangedSubviews.forEach { (view) in
            removeFully(view: view)
        }
    }
}

