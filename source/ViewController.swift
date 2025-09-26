//
//  ViewController.swift
//  1042S Checker
//
//  Created by Richard Pitkin on 18/01/2019.
//  Copyright © 2019 TConsult Ltd. All rights reserved.
//

import Cocoa

class ViewController: NSViewController {


    @IBOutlet var errorLog: NSTextView!
    @IBOutlet weak var suppressPaddingErrors: NSButton!
    @IBOutlet weak var postID: NSTextField!
    @IBOutlet weak var origCell: NSTextField!
    @IBOutlet weak var impCell: NSTextField!
    
    var formData = form1042S()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }

    @IBOutlet weak var chosenFile: NSTextField!
    override var representedObject: Any? {
        didSet {
        // Update the view, if already loaded.
        }
    }

    @IBAction func OpenFile(_ sender: Any) {
        let openPanel = NSOpenPanel();
        openPanel.allowsMultipleSelection = false;
        openPanel.canChooseDirectories = false;
        openPanel.canCreateDirectories = false;
        openPanel.canChooseFiles = true;
        let i = openPanel.runModal();
        
        if (i == NSApplication.ModalResponse.OK)
        {
            let path = openPanel.url!.path;
            self.chosenFile.stringValue = path;
            
            ScanFile(filepath: self.chosenFile.stringValue)
        }
    }
    
    @IBAction func RescanFile(_ sender: Any) {
        if (self.chosenFile.stringValue != "")
        {
            ScanFile(filepath: self.chosenFile.stringValue)
        }
    }
    
    @IBAction func SaveASCII(_ sender: Any) {
        
        let savePanel = NSSavePanel();
        savePanel.canCreateDirectories = true;
        let i = savePanel.runModal();
        
        if (i == NSApplication.ModalResponse.OK)
        {
            let path = savePanel.url!.path;
            self.formData.SaveASCII(filePath: path)
        }

        
       
    }
    
    @IBAction func OpenASCII(_ sender: Any) {
        let openPanel = NSOpenPanel();
        openPanel.allowsMultipleSelection = false;
        openPanel.canChooseDirectories = false;
        openPanel.canCreateDirectories = false;
        openPanel.canChooseFiles = true;
        let i = openPanel.runModal();
        
        if (i == NSApplication.ModalResponse.OK)
        {
            let path = openPanel.url!.path;
            self.chosenFile.stringValue = path;
            
            let suppress = self.suppressPaddingErrors.state == .on
            
            formData.loadASCIIFile(filePath: path, suppressPadding: suppress);
            
            outputErrorList()
            
        }
        
    }
    
    @IBAction func RescanASCII(_ sender: Any) {
        if (self.chosenFile.stringValue != "")
        {
            let suppress = self.suppressPaddingErrors.state == .on
            formData.loadASCIIFile(filePath: self.chosenFile.stringValue, suppressPadding: suppress);
            
            outputErrorList()
        }

    }


    @IBAction func SaveTSV(_ sender: Any)
    {
        let savePanel = NSSavePanel();
        savePanel.canCreateDirectories = true;
        let i = savePanel.runModal();
        
        if (i == NSApplication.ModalResponse.OK)
        {
            let path = savePanel.url!.path;
            self.formData.SaveTabSeparatedValues(filePath: path)
        }
    }

    func ScanFile(filepath: String)
    {
        let suppress = self.suppressPaddingErrors.state == .on
        formData.loadCSVFile(filePath: filepath, suppressPadding: suppress);
        
        outputErrorList()
    }
    

    func outputErrorList()
    {
        var logText = "No errors found in 1042-S data\n"
        
        
        
        if formData.formValid == false
        {
            logText = ""
            
            if formData.crossRecordErrors != ""
            {
                logText += "----------------------------\n"
                logText += "- Cross record errors\n"
                logText += "----------------------------\n\n"
                logText += formData.crossRecordErrors
            }
            
            logText += "----------------------------\n"
            logText += "- record field errors\n"
            logText += "----------------------------\n\n"
            
            for record in self.formData.recordList
            {
                let recordErrorMessages = record.getErrorMessages()
                for errorMessage in recordErrorMessages
                {
                    logText += "\(errorMessage)\n";
                }
            }
        }
        
        self.errorLog.string = logText

    }
    
    @IBAction func performAggregation(_ sender: Any) {
        formData.aggregateQRecords()
    }
    
    @IBAction func exportErrorListCSV(_ sender: Any) {
                
        let savePanel = NSSavePanel();
        savePanel.canCreateDirectories = true;
        let i = savePanel.runModal();
        
        if (i == NSApplication.ModalResponse.OK)
        {
            let path = savePanel.url!.path;
            
            let origCell = self.origCell.stringValue == "" ? self.origCell.placeholderString : self.origCell.stringValue
            let impCell = self.impCell.stringValue == "" ? self.impCell.placeholderString : self.impCell.stringValue
            
            self.formData.SaveErrorCSV(filePath: path, postID: self.postID.stringValue, origCell: origCell!, impCell: impCell!)
        }
    }
}

