//
//  PickupLocationVC.swift
//  Stashfin
//
//  Created by Mac on 21/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import GooglePlaces
import GoogleMaps


class PickupLocationVC: UIViewController {
    
    @IBOutlet weak var mapBGView: UIView!
    @IBOutlet weak var staticTitleLabel: UILabel!
    @IBOutlet weak var staticDescriptionLabel: UILabel!
    @IBOutlet weak var locationAddressLabel: UILabel!
    
    @IBOutlet weak var changeLocationButton: UIButton!
    @IBOutlet weak var buttonView: NextButtonView!
    
    private var address: String?
    private var coordinates: CLLocationCoordinate2D?
    private var mapView: GMSMapView!

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            DispatchQueue.main.async {
                self.setGoogleMap()
            }
        }
    }
    
    func setData(address: String?, coordinates: CLLocationCoordinate2D? = nil) {
        self.address = address
        self.coordinates = coordinates
    }
    
    private func setupView() {
        
        buttonView.setProperties(nextBtnTitle: "Confirm Location", delegate: self)
        
        staticTitleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        staticTitleLabel.text = "Select Pickup Location"
        
        staticDescriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(14)
        staticDescriptionLabel.text = "Your pickup will be schedule on pin location"
        
        locationAddressLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        locationAddressLabel.text = self.address
        
        changeLocationButton.setTitle("Change Location", for: .normal)
        changeLocationButton.setTitleColor(Color.DARK_RED, for: .normal)
        changeLocationButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(17)
    }
    
    private func setGoogleMap() {
        
        var coord: CLLocationCoordinate2D!
        if let coordinates = self.coordinates {
            coord = coordinates
        }
        else {
            coord = CLLocationCoordinate2D(latitude: 28.70, longitude: 77.10)
        }
        
        let camera = GMSCameraPosition.camera(withLatitude: coord.latitude, longitude: coord.longitude, zoom: 16.0)
        self.mapView = GMSMapView.map(withFrame: CGRect(x: 0, y: 0, width: self.mapBGView.frame.size.width, height: self.mapBGView.frame.size.height), camera: camera)
        self.mapBGView.addSubview(self.mapView)
        
        let pin = UIImageView(frame: CGRect(x: 0, y: 0, width: 21, height: 21))
        pin.center = self.mapView.center
        pin.image = UIImage(named: "map_pin")
        self.mapView.addSubview(pin)
        
        if self.coordinates == nil, let address = self.address {
            CLGeocoder().geocodeAddressString(address, completionHandler: {(placemarks, error) -> Void in
                
                if let placemark = placemarks?.first {
                    let coordinates: CLLocationCoordinate2D = placemark.location!.coordinate
                    self.mapView.moveCamera(GMSCameraUpdate.setTarget(coordinates))
                }
                
                // Delay execution of my block for 2 seconds.
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
                    guard let self = self else {
                        return
                    }
                    
                    DispatchQueue.main.async {
                        self.mapView.delegate = self
                    }
                }
            })
        }
        else {
            self.mapView.delegate = self
        }
    }
    
    @IBAction func changeLocationButtonAction(_ sender: Any) {
        let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
        
        if let vc = st.instantiateViewController(withIdentifier: "SearchLocationVC") as? SearchLocationVC {
            vc.setData(delegate: self)
            self.modalPresentationStyle = .popover
            self.present(vc, animated: true)
        }
    }
}

extension PickupLocationVC: GMSMapViewDelegate {
    
    func mapView(_ mapView: GMSMapView, idleAt position: GMSCameraPosition) {
        
        // Get Latitude And Longitude Of Your Pin(ImageView)
        self.coordinates = CLLocationCoordinate2DMake(position.target.latitude, position.target.longitude)
        
        GMSGeocoder().reverseGeocodeCoordinate(self.coordinates!) { (response, error) in
            
            guard let address = response?.firstResult(), let lines = address.lines else {
                return
            }
            
            self.locationAddressLabel.text = lines.joined(separator: "\n")
            self.address = self.locationAddressLabel.text
        }
    }
}

extension PickupLocationVC: SearchLocationVCDelegate {
    func selectedLocation(place: GMSPlace) {
        self.setData(address: place.name! + " " + place.formattedAddress!)
        locationAddressLabel.text = self.address
        self.coordinates = place.coordinate
                
        self.mapView.moveCamera(GMSCameraUpdate.setTarget(place.coordinate))
    }
}

extension PickupLocationVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        
        if let vc = CommonUtils.shared().getSpecificVC(targetClass: SchedulePickupVC.self, navController: CommonHandler.shared().loginNavController) as? SchedulePickupVC {
            vc.update(address: self.address, coordinates: self.coordinates)
            CommonHandler.shared().loginNavController.popViewController(animated: true)
        }
    }
}

