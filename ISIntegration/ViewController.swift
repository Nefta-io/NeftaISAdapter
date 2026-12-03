//
//  ViewController.swift
//  IronSourceSwiftDemoApp
//
//  Created by Alon Dotan on 19/05/2020.
//  Copyright © 2017 ironsrc. All rights reserved.
//

import UIKit
import Foundation
import IronSource
import NeftaSDK
import OSLog

class ViewController: UIViewController {

    public var _log = Logger(subsystem: "com.nefta.is", category: "general")
    
    @IBOutlet weak var _title: UILabel!
    @IBOutlet weak var _testSuite: UIButton!
    
    private enum TestGroup {
        case Control
        case Optimized
        case NeftaDecides
        case Simulator
    }
    
    @IBOutlet weak var _groupView: UIView!
    @IBOutlet weak var _controlButton: UIButton!
    @IBOutlet weak var _optimizedButton: UIButton!
    @IBOutlet weak var _indifferentButton: UIButton!
    @IBOutlet weak var _simulatorButton: UIButton!
    
    @IBOutlet weak var _interstitialUi: InterstitialUi!
    @IBOutlet weak var _rewardedUi: RewardedUi!
    @IBOutlet weak var _interstitialSim: InterstitialSim!
    @IBOutlet weak var _rewardedSim: RewardedSim!
    
    private var _isLevelPlayReady = false
    private var _isNeftaReady = false
    private var _neftaConfig: InitConfiguration?
    private var _groupChosen = false
    private var _adLogicStarted = false
    private var _testGroup: TestGroup?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        InitializeUI()
        //DebugServer.Init(viewController: self)
        
        NeftaPlugin.EnableLogging(enable: true)
        ISNeftaCustomAdapter.Init(appId: "5759667955302400", sendImpressions: true, onReady: { initConfig in
            print("Nefta initialized, nuid: \(initConfig._nuid)")
            self._neftaConfig = initConfig
            self._isNeftaReady = true
            
            if self._groupChosen && self._testGroup == .NeftaDecides {
                self.StartAdLogic(isOptimized: initConfig._isSessionOptimized)
            }
            self.OnAdLogicReady()
        })
        
        if let path = Bundle.main.path(forResource: "config", ofType: "plist"), let dict = NSDictionary(contentsOfFile: path) {
            if let ironSourceKey = dict["IS_KEY"] as? String {
                LevelPlay.setMetaDataWithKey("is_test_suite", value: "enable")
                
                let requestBuilder = LPMInitRequestBuilder(appKey: ironSourceKey)
                let initRequest = requestBuilder.build()
                LevelPlay.initWith(initRequest)
                { config, error in
                    guard error == nil else {
                        print("NeftaPluginIS sdk initialization failed, error =\(error?.localizedDescription ?? "unknown error")")
                        return
                    }
                    print("NeftaPluginIS sdk initialization succeeded")
                    self._isLevelPlayReady = true
                    self.OnAdLogicReady()
                }
                
                _testSuite.addTarget(self, action: #selector(onTestSuite), for: .touchUpInside)
            }
        }
    }
    
    @objc func onTestSuite() {
        LevelPlay.launchTestSuite(self)
    }
    
    private func OnAdLogicReady() {
        if _isLevelPlayReady && _isNeftaReady {
            _interstitialUi.OnAdLogicReady()
            _rewardedUi.OnAdLogicReady()
            
            _interstitialSim.OnAdLogicReady()
            _rewardedSim.OnAdLogicReady()
        }
    }
    
    private func InitializeUI() {
        _title!.text = "Nefta Adapter for\n LevelPlay \(LevelPlay.sdkVersion())"
        
        _controlButton.addTarget(self, action: #selector(OnControlClick), for: .touchUpInside)
        _optimizedButton.addTarget(self, action: #selector(OnOptimizedClick), for: .touchUpInside)
        _indifferentButton.addTarget(self, action: #selector(OnIndifferentClick), for: .touchUpInside)
        _simulatorButton.addTarget(self, action: #selector(OnSimulatorClick), for: .touchUpInside)
    }
    
    @objc func OnControlClick() {
        ChooseGroup(testGroup: .Control)
    }
    
    @objc func OnOptimizedClick() {
        ChooseGroup(testGroup: .Optimized)
    }
    
    @objc func OnIndifferentClick() {
        ChooseGroup(testGroup: .NeftaDecides)
    }
    
    @objc func OnSimulatorClick() {
        ChooseGroup(testGroup: .Simulator)
    }
    
    private func ChooseGroup(testGroup: TestGroup) {
        _groupView.isHidden = true
        _groupChosen = true
        _testGroup = testGroup
        
        if testGroup == .Simulator {
            NeftaPlugin.SetInterstitialLogic(isOptimized: true)
            NeftaPlugin.SetRewardedLogic(isOptimized: true)
            _interstitialSim.Init(viewController: self)
            _rewardedSim.Init(viewController: self)
            
            self._isLevelPlayReady = true
            self.OnAdLogicReady()
            return
        }
        if testGroup == .Control {
            StartAdLogic(isOptimized: false)
        } else if testGroup == .Optimized {
            StartAdLogic(isOptimized: true)
        } else if testGroup == .NeftaDecides, let config = _neftaConfig {
            StartAdLogic(isOptimized: config._isSessionOptimized)
        }
    }
    
    private func StartAdLogic(isOptimized: Bool) {
        if _adLogicStarted {
            return
        }
        _adLogicStarted = true
        
        print("Starting LevelPlay as \(isOptimized ? "optimized" : "control")")
        NeftaPlugin.SetInterstitialLogic(isOptimized: isOptimized)
        NeftaPlugin.SetRewardedLogic(isOptimized: isOptimized)
        if isOptimized {
            _interstitialUi.Init(logic: InterstitialOptimized(), viewController: self)
            _rewardedUi.Init(logic: RewardedOptimized(), viewController: self)
        } else {
            _interstitialUi.Init(logic: InterstitialDefault(), viewController: self)
            _rewardedUi.Init(logic: RewardedDefault(), viewController: self)
        }
    }
}

