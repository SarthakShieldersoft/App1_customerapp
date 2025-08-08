//
//  CameraViewController.swift
//  Stashfin
//
//  Created by Kshitij Negi on 27/09/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import AVFoundation
import CoreVideo
import MLKitFaceDetection
import MLKit
import UIKit

protocol CameraViewControllerDelegate {
    func didCapturePhoto(photo : UIImage)
}

enum FaceMovements {
    case UP
    case DOWN
    case RIGHT
    case LEFT
    case SMILE
}

class CameraViewController: UIViewController {
    
    private var isUsingFrontCamera = true
    private lazy var captureSession = AVCaptureSession()
    private var lastFrame: CVImageBuffer?
    private lazy var sessionQueue = DispatchQueue(label:"com.google.mlkit.visiondetector.SessionQueue")
    @IBOutlet private weak var cameraView: UIView!
    @IBOutlet private weak var previewOverlayView: UIImageView!
    @IBOutlet private weak var gifImage: UIImageView!
    @IBOutlet private weak var staticlbl: UILabel!
    @IBOutlet private weak var bottomLbl: UILabel!
    
    var delegate : CameraViewControllerDelegate?
    private var time : Date?
    private var timeAfter2Sec : Date?
    private var restrictLivelinessTasks: Bool?
    private var isSideFaced = false

    private var movementList = [FaceMovements]()
    private var randomInstructions = [FaceMovements]()
    
    private let cameraViewRadius = (AppDelegate.instance.window!.frame.size.width * 75/100)/2
    private let borderWidth = 5.0

    private func addMovements(){
        movementList.append(FaceMovements.UP)
        movementList.append(FaceMovements.DOWN)
        movementList.append(FaceMovements.LEFT)
        movementList.append(FaceMovements.RIGHT)
        movementList.append(FaceMovements.SMILE)
        
        resetMovements()
    }
    
    private func resetMovements(){
        randomInstructions.removeAll()

        //Declaring Number of instructions
        var totalInstruction = 2
        
        if self.restrictLivelinessTasks == true {
            totalInstruction = 0
        }

        let count = min(movementList.count, totalInstruction)

        while (randomInstructions.count < count) {
            if let element = movementList.randomElement(), !randomInstructions.contains(element) {
                randomInstructions.append(element)
            }
        }
        gifImage.isHidden = randomInstructions.isEmpty ? true : false
        bottomLbl.text = randomInstructions.isEmpty ? "" : "kindly follow instructions and face prototype for your verification"
    }
    
    func setData(restrictLivelinessTasks: Bool?) {
        self.restrictLivelinessTasks = restrictLivelinessTasks
    }
    
    private func verifyInstruction(instruction: FaceMovements, faceData: Face) -> Bool {
        timeAfter2Sec = Date()
        let differenceInSeconds = Int((timeAfter2Sec?.timeIntervalSince(time!))!)
        
        if instruction == FaceMovements.UP {
            if differenceInSeconds == 1 {
                staticlbl.text = "Please look Up"
            }
            setGif(fileName: "face_detection_liveliness_task_up.gif")
            return detectUpMovement(face: faceData)
        }
        else if instruction == FaceMovements.DOWN {
            if differenceInSeconds == 1 {
                staticlbl.text = "Please look Down"
            }
            setGif(fileName: "face_detection_liveliness_task_down.gif")
            return detectDownMovement(face: faceData)
        }
        else if instruction == FaceMovements.LEFT {
            if differenceInSeconds == 1 {
                staticlbl.text = "Turn your face towards Left"
            }
            setGif(fileName: "face_detection_liveliness_task_right.gif")
            return detectLeftMovement(face: faceData)
        }
        else if instruction == FaceMovements.RIGHT {
            if differenceInSeconds == 1 {
                staticlbl.text = "Turn your face towards Right"
            }
            setGif(fileName: "face_detection_liveliness_task_left.gif")
            return detectRightMovement(face: faceData)
        }
        else if instruction == FaceMovements.SMILE {
            if differenceInSeconds == 1 {
                staticlbl.text = "Please smile"
            }
            setGif(fileName: "face_detection_liveliness_task_smile.gif")
            return detectSmileMovement(face: faceData)
        }
        return false
    }
    
    private func detectUpMovement(face: Face) -> Bool {
        return face.hasHeadEulerAngleX && face.headEulerAngleX > 20
    }
    
    private func detectDownMovement(face: Face) -> Bool {
        return face.hasHeadEulerAngleX && face.headEulerAngleX < -15
    }
    
    private func detectRightMovement(face: Face) -> Bool {
        return face.hasHeadEulerAngleY && face.headEulerAngleY > 20
    }
    
    private func detectLeftMovement(face: Face) -> Bool {
        return face.hasHeadEulerAngleY && face.headEulerAngleY < -10
    }
    
    private func detectSmileMovement(face: Face) -> Bool {
        return face.hasSmilingProbability && face.smilingProbability > 0.65
    }
    private func detectSidedFace(face: Face) -> Bool {
        return detectRightMovement(face: face) || detectLeftMovement(face: face) || detectUpMovement(face: face) || detectDownMovement(face: face)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        staticlbl.textColor = Color.MILD_GREEN
        staticlbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(22)
        
        bottomLbl.textColor = UIColor.gray
        bottomLbl.font = CustomFont.shared().GETFONT_REGULAR(20)
           
        cameraView.setCornerRadius(radius: self.cameraViewRadius)
        self.addCameraViewBorder()
        
        previewOverlayView.setCornerRadius(radius: self.cameraViewRadius - self.borderWidth)
        previewOverlayView.contentMode = .scaleAspectFill

        addMovements()
        setUpCaptureSessionOutput()
        setUpCaptureSessionInput()
    }
    
    private func setGif(fileName: String){
        timeAfter2Sec = Date()
        let differenceInSeconds = Int((timeAfter2Sec?.timeIntervalSince(time!))!)
        
        if differenceInSeconds == 0 {
            if let url = Bundle.main.url(forResource: fileName.replacingOccurrences(of: ".gif", with: ""), withExtension: "gif") {
                do {
                    gifImage.image = UIImage.sd_animatedGIF(with: try Data(contentsOf: url, options: []))
                }
                catch {}
            }
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        startSession()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        stopSession()
    }
        
    private func setUpCaptureSessionOutput() {
        
        sessionQueue.async {
            self.captureSession.beginConfiguration()
            // When performing latency tests to determine ideal capture settings,
            // run the app in 'release' mode to get accurate performance metrics
            self.captureSession.sessionPreset = AVCaptureSession.Preset.medium
            
            let output = AVCaptureVideoDataOutput()
            output.videoSettings = [(kCVPixelBufferPixelFormatTypeKey as String): kCVPixelFormatType_32BGRA]
            output.alwaysDiscardsLateVideoFrames = true
            output.setSampleBufferDelegate(self, queue: DispatchQueue(label: "com.google.mlkit.visiondetector.VideoDataOutputQueue"))

            if self.captureSession.canAddOutput(output) {
                self.captureSession.addOutput(output)
            }
            self.captureSession.commitConfiguration()
        }
    }
    
    private func captureDevice() -> AVCaptureDevice? {
        let cameraPosition: AVCaptureDevice.Position = self.isUsingFrontCamera ? .front : .back

        let discoverySession = AVCaptureDevice.DiscoverySession(deviceTypes: [.builtInWideAngleCamera], mediaType: .video, position: .unspecified)
        return discoverySession.devices.first { $0.position == cameraPosition }
    }
    
    private func setUpCaptureSessionInput() {
        sessionQueue.async {
            if let device = self.captureDevice() {
                do {
                    self.captureSession.beginConfiguration()
                    for input in self.captureSession.inputs {
                        self.captureSession.removeInput(input)
                    }
                    
                    let input = try AVCaptureDeviceInput(device: device)
                    
                    if self.captureSession.canAddInput(input) {
                        self.captureSession.addInput(input)
                    }
                    self.captureSession.commitConfiguration()
                }
                catch {
                    print("Failed to create capture device input: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func startSession() {
        sessionQueue.async {
            self.captureSession.startRunning()
        }
    }
    
    private func stopSession() {
        sessionQueue.async {
            self.captureSession.stopRunning()
        }
    }
    
    private func imageOrientation() -> UIImage.Orientation {
        return isUsingFrontCamera ? .leftMirrored : .right
    }
    
    private func updatePreviewOverlayViewWithLastFrame() {
        if let imageBuffer = lastFrame {
            self.updatePreviewOverlayViewWithImageBuffer(imageBuffer)
        }
    }
    
    private func updatePreviewOverlayViewWithImageBuffer(_ imageBuffer: CVImageBuffer?) {
        if let imageBuffer = imageBuffer, let image = createUIImage(from: imageBuffer) {
            previewOverlayView.image = image
        }
    }
    
    private func createUIImage(from imageBuffer: CVImageBuffer) -> UIImage? {
        let ciImage = CIImage(cvPixelBuffer: imageBuffer)
        let context = CIContext(options: nil)
        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else { return nil }
        return UIImage(cgImage: cgImage, scale: 1.0 , orientation: imageOrientation())
    }
    
    private func addCameraViewBorder(borderColor: CGColor = Color.DARK_RED.cgColor){
        cameraView.addViewBorder(borderColor: borderColor, borderWith: borderWidth, borderCornerRadius: cameraViewRadius)

    }
}

extension CameraViewController: AVCaptureVideoDataOutputSampleBufferDelegate {
    
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            print("Failed to get image buffer from sample buffer.")
            return
        }
        // Evaluate `self.currentDetector` once to ensure consistency throughout this method since it
        // can be concurrently modified from the main thread.
        
        let imageWidth = CGFloat(CVPixelBufferGetWidth(imageBuffer))
        let imageHeight = CGFloat(CVPixelBufferGetHeight(imageBuffer))
                
        lastFrame = imageBuffer
        let visionImage = VisionImage(buffer: sampleBuffer)
        visionImage.orientation = imageOrientation()
        
        detectFacesOnDevice(in: visionImage, width: imageWidth, height: imageHeight)
    }
    
    private func capture(){
        if let imageBuffer = lastFrame {
            stopSession()
            
            if let img = createUIImage(from: imageBuffer) {
                delegate?.didCapturePhoto(photo: img.fixOrientation())
                self.navigationController?.popViewController(animated: true)
                delegate = nil
            }
        }
    }
    
    private func detectFacesOnDevice(in image: VisionImage, width: CGFloat, height: CGFloat) {
        // When performing latency tests to determine ideal detection settings, run the app in 'release'
        // mode to get accurate performance metrics.
        let options = FaceDetectorOptions()
        options.landmarkMode = .all
        options.contourMode = .all
        options.classificationMode = .all
        options.performanceMode = .accurate
        
        let faceDetector = FaceDetector.faceDetector(options: options)
        
        weak var weakSelf = self

        faceDetector.process(image) { faces, error in
            guard let self = weakSelf else {
                return
            }
            
            self.updatePreviewOverlayViewWithLastFrame()
            
            guard error == nil, let faces = faces, !faces.isEmpty else {
                DispatchQueue.main.async {
                    self.addCameraViewBorder()
                    self.staticlbl.text = "no face detected"
                    self.resetMovements()
                    self.time = nil
                }
                return
            }
            
            if faces.count > 1 {
                DispatchQueue.main.async {
                    self.addCameraViewBorder()
                    self.staticlbl.text = "Multiple Faces detected"
                    self.resetMovements()
                    self.time = nil
                }
            }
            else {
                DispatchQueue.main.async {
                    for face in faces {
                        let faceX = face.frame.origin.x + (face.frame.size.width/2)
                        let faceY = face.frame.origin.y + (face.frame.size.height/2)
                        let cameraViewX = width/2
                        let cameraViewY = height/2
                        let xRatio = faceX/cameraViewX
                        let yRatio = faceY/cameraViewY
                        
                        /*
                        //SA-2317
                        if face.leftEyeOpenProbability < 0.1 || face.rightEyeOpenProbability < 0.1 {
                            self.addCameraViewBorder()
                            self.staticlbl.text = "Please keep your eyes open"
                            self.time = nil
                        }
                        else
                         */
                        if xRatio > 0.80, xRatio < 1.5, yRatio > 0.70, yRatio < 1.5 {
                            let widthRatio = face.frame.size.width/width
                            let heightRatio = face.frame.size.height/height
                            
                            if widthRatio > 0.35, heightRatio > 0.35 {
                                if widthRatio > 0.75, heightRatio > 0.75 {
                                    self.addCameraViewBorder()
                                    self.resetMovements()
                                    self.time = nil
                                    self.staticlbl.text = "Please keep the phone a little away from your face"
                                }
                                else {
                                    self.addCameraViewBorder(borderColor: Color.MILD_GREEN.cgColor)
                                    
                                    if self.time == nil {
                                        self.time = Date()
                                    }
                                    else {
                                        self.timeAfter2Sec = Date()
                                        let differenceInSeconds = Int((self.timeAfter2Sec?.timeIntervalSince(self.time!))!)
                                        
                                        if !self.randomInstructions.isEmpty {
                                            let instructions = self.randomInstructions.first
                                            
                                            if (self.verifyInstruction(instruction: instructions!, faceData: face)){
                                                self.staticlbl.text = "Brilliant!"
                                                self.randomInstructions.removeFirst()
                                                self.time = nil
                                            }
                                        }
                                        else {
                                            self.staticlbl.text = self.isSideFaced ? "Hold still for picture and keep your face straight" : "Hold still for picture"
                                            self.bottomLbl.text = ""
                                            self.gifImage.isHidden = true
                                            
                                            if differenceInSeconds == 2 {
                                                if !self.detectSidedFace(face: face) {
                                                    self.capture()
                                                } else {
                                                    self.time = nil
                                                    self.isSideFaced = true
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            else {
                                self.addCameraViewBorder()
                                self.staticlbl.text = "Please bring your face closer and center to the camera"
                                self.resetMovements()
                                self.time = nil
                            }
                        }
                        else {
                            self.addCameraViewBorder()
                            self.resetMovements()
                            self.time = nil
                            self.staticlbl.text = "Kindly keep your face inside box"
                        }
                    }
                }
            }
        }
    }
}
