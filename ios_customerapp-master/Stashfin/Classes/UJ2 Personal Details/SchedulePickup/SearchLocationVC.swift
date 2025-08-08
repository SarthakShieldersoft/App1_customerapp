//
//  SearchLocationVC.swift
//  Stashfin
//
//  Created by Mac Mini on 01/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import GooglePlaces


protocol SearchLocationVCDelegate {
    func selectedLocation(place: GMSPlace)
}


class SearchCell: UITableViewCell {
    @IBOutlet weak var titleLabel: UILabel!
}

class SearchLocationVC: UIViewController {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var tableView: UITableView!
    
    private var searchOptionArray: [GMSAutocompletePrediction] = []
    private var placesClient: GMSPlacesClient!
    private var token: GMSAutocompleteSessionToken!
    private var delegate: SearchLocationVCDelegate?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        titleLabel.font = CustomFont.shared().GETFONT_REGULAR(19)
        titleLabel.text = "Search Location"
        searchBar.setProperties()
        searchBar.placeholder = "Search your location"
        
        tableView.tableFooterView = UIView()
        
        token = GMSAutocompleteSessionToken.init()
        placesClient = GMSPlacesClient.shared()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        searchBar.resignFirstResponder()
    }
    
    func setData(delegate: SearchLocationVCDelegate?) {
        self.delegate = delegate
    }
    
    private func callSearchLocation(text: String) {
        
        self.searchOptionArray.removeAll()
        self.tableView.reloadData()
        
        // Create a type filter.
        let filter = GMSAutocompleteFilter()
        filter.countries = ["in"]
                
        placesClient.findAutocompletePredictions(fromQuery: text,
                                                 filter: filter,
                                                 sessionToken: token,
                                                 callback: { (results, error) in
                                                    
                                                    if let _ = error { return }
                                                    
                                                    if let results = results {
                                                        self.searchOptionArray.append(contentsOf: results)
                                                        self.tableView.reloadData()
                                                    }})
    }
    
    @IBAction func closeButtonAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
}

extension SearchLocationVC: UISearchBarDelegate {
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        handleSearchResult()
    }
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        handleSearchResult()
    }
    
    //on keyboard clear button this method is called
    func searchBarShouldEndEditing(_ searchBar: UISearchBar) -> Bool {
        handleSearchResult()
        return true
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = ""
        searchBar.resignFirstResponder()
        handleSearchResult()
    }
    
    private func handleSearchResult() {
        if let text = searchBar.text, !text.isEmpty {
            callSearchLocation(text: text)
        }
        else {
            self.searchOptionArray = []
            tableView.reloadData()
        }
    }
}

extension SearchLocationVC: UITableViewDelegate, UITableViewDataSource  {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.searchOptionArray.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return max(UITableView.automaticDimension, 44)
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let prediction = self.searchOptionArray[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "SearchCell", for: indexPath) as! SearchCell
        
        let fullAttributedString = NSMutableAttributedString()
         
        fullAttributedString.append(NSAttributedString(string: "\(prediction.attributedPrimaryText.string)\n",
                                                              attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(16)]))

        fullAttributedString.append(NSAttributedString(string: prediction.attributedSecondaryText?.string ?? "",
                                                               attributes: [.font: CustomFont.shared().GETFONT_REGULAR(16)]))

        
//        let boldFont = CustomFont.shared().GETFONT_SEMI_BOLD(16)
//        let regularFont = CustomFont.shared().GETFONT_REGULAR(16)
//        let bolded = prediction.attributedPrimaryText.mutableCopy() as! NSMutableAttributedString
//
//        bolded.enumerateAttribute(NSAttributedString.Key.gmsAutocompleteMatchAttribute, in: NSMakeRange(0, bolded.length), options: []) {
//            (value, range: NSRange, stop: UnsafeMutablePointer<ObjCBool>) -> Void in
//            let font = (value == nil) ? regularFont : boldFont
//            bolded.addAttribute(NSAttributedString.Key.font, value: font, range: range)
//        }
        
        cell.titleLabel.attributedText = fullAttributedString
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        let prediction = self.searchOptionArray[indexPath.row]

        // Specify the place data types to return.
        let fields: GMSPlaceField = GMSPlaceField(rawValue: UInt(GMSPlaceField.name.rawValue) |
                                                  UInt(GMSPlaceField.placeID.rawValue) | UInt(GMSPlaceField.coordinate.rawValue) | UInt(GMSPlaceField.formattedAddress.rawValue))

        placesClient.fetchPlace(fromPlaceID: prediction.placeID, placeFields: fields, sessionToken: token, callback: {
            (place: GMSPlace?, error: Error?) in
            
            if let place = place {
                self.delegate?.selectedLocation(place: place)
            }
            
            self.dismiss(animated: true)
        })
    }
}
