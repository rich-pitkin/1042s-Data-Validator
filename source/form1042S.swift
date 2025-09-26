//
//  form1042.swift
//  1042S Checker
//
//  Created by Richard Pitkin on 31/01/2019.
//  Copyright © 2019 TConsult Ltd. All rights reserved.
//

import Foundation

class form1042S
{
    var recordList: [record1042S] = []
    var errorList: [errorItem] = []
    var openingTRec: TRecord? = nil
    
    var crossRecordErrors: String = ""
    
    var formValid = true
    
    init()
    {
        
    }
    
    func loadASCIIFile(filePath:String, suppressPadding:Bool)
    {
        // clear any existing records
        self.recordList = []
        self.openingTRec = nil
        self.crossRecordErrors = ""
        
        let fileURL = URL(fileURLWithPath: filePath);
        
        do
        {
            let fileText = try String(contentsOf: fileURL, encoding: .utf8);
            
            load1042SASCIIFileData(fileText: fileText, suppressPadding: suppressPadding);
        }
        catch {/* error handling here */}
    }
    
    func loadCSVFile(filePath:String, suppressPadding:Bool)
    {
        // clear any existing records
        self.recordList = []
        self.openingTRec = nil
        self.crossRecordErrors = ""
        
        let fileURL = URL(fileURLWithPath: filePath);
        
        do
        {
            let fileText = try String(contentsOf: fileURL, encoding: .utf8);
            
            load1042SFileData(fileText: fileText, suppressPadding: suppressPadding);
        }
        catch {/* error handling here */}
    }
    
    func load1042SASCIIFileData(fileText:String, suppressPadding:Bool)
    {
        var lineNum = 1
        self.formValid = true
        self.errorList = []
        // split into lines
        fileText.enumerateLines { (line, _) in
            var newRec: record1042S?

            // get the first char of the line to determine the record type
            if line.count > 0
            {
                switch line.prefix(1)
                {
                case "T":
                    newRec = TRecord(line: lineNum)
                case "W":
                    newRec = WRecord(line: lineNum)
                case "Q":
                    newRec = QRecord(line: lineNum)
                case "C":
                    newRec = CRecord(line: lineNum)
                case "F":
                    newRec = FRecord(line: lineNum)
                default:
                    break;
                }
            }
            
            if (newRec != nil)
            {
                newRec!.loadRecFromASCIILine(recordText: line, suppressPadding: suppressPadding)
                
                
                if (newRec != nil)
                {
                    if (newRec!.errorList.isEmpty == false)
                    {
                        self.formValid = false;
                        self.errorList.append(contentsOf: newRec!.errorList)
                    }
                    self.recordList.append(newRec!)
                }
            }
            
            lineNum += 1
        }
        
        buildRecordStructure()
        crossRecordValidation()
        
        if self.crossRecordErrors != ""
        {
            self.formValid = false
        }
    }
    
    func load1042SFileData(fileText:String, suppressPadding:Bool)
    {
        var lineNum = 1
        self.formValid = true
        self.errorList = [];
        
        // check each line in the file
        fileText.enumerateLines { (line, _) in
            
            // trim off everything after the last 'CR'
            var recordText = line
            
            if let endOfRecordIndex = recordText.range(of: "CR", options:NSString.CompareOptions.backwards)?.upperBound
            {
                recordText = String(recordText[..<endOfRecordIndex])
            }

            let fields = recordText.components(separatedBy: "\t")
            var newRec: record1042S?

            

            
            // check the first field of each row
            switch fields[0]
            {
            case "T":
                newRec = TRecord(line: lineNum)
            case "W":
                newRec = WRecord(line: lineNum)
            case "Q":
                newRec = QRecord(line: lineNum)
            case "C":
                newRec = CRecord(line: lineNum)
            case "F":
                newRec = FRecord(line: lineNum)
            default:
                break;
            }
            
            if (newRec != nil)
            {
                _ = newRec!.loadRec(fields: fields, suppressPadding: suppressPadding)
                
                
                if (newRec != nil)
                {
                    if (newRec!.errorList.isEmpty == false)
                    {
                        self.formValid = false;
                        self.errorList.append(contentsOf: newRec!.errorList)
                    }
                    self.recordList.append(newRec!)
                }
            }
            
            lineNum += 1
        }
        
        buildRecordStructure()
        crossRecordValidation()
        
        if self.crossRecordErrors != ""
        {
            self.formValid = false
        }
    }
    
    func SaveASCII(filePath: String)
    {
        // open the file save dialog to get a path to save to
        
        // generate the ASCII file contents
        var ASCIIContents = ""
        for record in self.recordList
        {
            ASCIIContents += record.generateASCIIRecord()
        }
        
        let fileURL = URL(fileURLWithPath: filePath);
        //writing
        do {
            try ASCIIContents.write(to: fileURL, atomically: false, encoding: .utf8)
        }
        catch {/* error handling here */}
        
    }
    
    func SaveTabSeparatedValues(filePath: String)
    {
        var TSVContents = ""
        var currentRecType = form1042SConstants.RecordType.X
        for record in self.recordList
        {
            if (currentRecType != record.recordType)
            {
                TSVContents += record.generateTSVFieldTitles();
                currentRecType = record.recordType
            }
            
            TSVContents += record.generateTSVRecord()
        }
        
        let fileURL = URL(fileURLWithPath: filePath);
        //writing
        do {
            try TSVContents.write(to: fileURL, atomically: false, encoding: .utf8)
        }
        catch {/* error handling here */}
    }
    
    func crossRecordValidation()
    {
        // check records are in the correct order (T [WQ*C]* F) and at least one of each T, W, Q, C & F record
        checkRecordStructure()

        // check record sequence numbers are sequential
        checkRecordsAreSequential()
        
        // check that all references to state, province and country code are consistent in T, W and Q records
        // hmmm...
        
        
        // Pro Rata Basis Reporting must match between Q records and their parent W record
        checkMatchingFieldsInQandWRecords(wRecfield: "proRataBasisReporting", qRecfield: "proRataBasisReporting", fieldDisplayName: "Pro Rata Basis Reporting")
        
        // check payers name in the Q record against the withholding agent's name in the parent W record. If the same then payer's name in the Q record should be blank
        checkPayersName()

        // chapter indicators in the W and Q records must match
        checkMatchingFieldsInQandWRecords(wRecfield: "withholdingInd", qRecfield: "chapInd", fieldDisplayName: "Chapter Indicator, (W record Withholding Indicator)")

        // amended return indicator must match between Q record and parent W record
        checkMatchingFieldsInQandWRecords(wRecfield: "amendReturnInd", qRecfield: "amendReturnInd", fieldDisplayName: "Amended Return Indicator")

        // 'Withholding Occurred in a Subsequent Year With Respect to a Partnership Interest' Indicator must match between Q record and parent W record
        checkMatchingFieldsInQandWRecords(wRecfield: "withholdingSubsequentYear", qRecfield: "withholdingSubsequentYear", fieldDisplayName: "Withholding in Subsequent Year")

        
        checkCRecordTotals()
        
        // F record Withholding agent count must be the number of W records contained in this transmission
        checkFRecordTotals()
        
        checkUFIsAreSequential()
    }
    
    func checkFRecordTotals()
    {
        if let tRec = self.openingTRec
        {
            if tRec.fRecs.count == 1
            {
                let fRec = tRec.fRecs[0]
                    
                if let fRecWACountField = fRec.findField(byName: "withholdingAgentCount")
                {
                    if let fRecWACount = Int(fRecWACountField.value)
                    {
                        if fRecWACount != tRec.wRecs.count
                        {
                            addErrorMessage(record: fRec, message: "F Record expects \(fRecWACount) W Record(s), but \(tRec.wRecs.count) W record(s) supplied")
                        }
                    }
                }
            }
            else
            {
                addErrorMessage(record: tRec, message: "must be exactly one F record for this transmission, \(tRec.fRecs.count) F records supplied")
            }

        }
    }
    
    func checkCRecordTotals()
    {
        if (self.openingTRec != nil)
        {
            for wRec in self.openingTRec!.wRecs
            {
                if wRec.cRecs.count == 1
                {
                    let cRec = wRec.cRecs[0]
                    
                    // C record total Q records - must be the number of Q records for the withholding agent
                    if let totalQRecs = cRec.findField(byName: "totalQRecords")
                    {
                        if let expectedQRecCount = Int(totalQRecs.value)
                        {
                            if wRec.qRecs.count != expectedQRecCount
                            {
                                addErrorMessage(record: cRec, message: "C Record expects \(expectedQRecCount) Q Records, but only \(wRec.qRecs.count) Q records supplied")
                            }
                        }
                    }
                    
                    // C record total gross amount paid must be the sum of all Q record's gross income for this withholding agent
                    checkCRecTotal(cRec: cRec, qRecList: wRec.qRecs, cRecFieldName: "totalGrossAmountPaid", qRecFieldName: "grossIncome", CRecDisplayName: "Total Gross Amount Paid", QRecDisplayName: "Gross Income")
                    
                    // C record total withholding credit must be the sum of all Q record's total withholding credit for this withholding agent
                    checkCRecTotal(cRec: cRec, qRecList: wRec.qRecs, cRecFieldName: "totalWithholdingCredit", qRecFieldName: "totalWithholdingCredit", CRecDisplayName: "Total Withholding Credit", QRecDisplayName: "Total Withholding Credit")

                }
                else
                {
                    addErrorMessage(record: wRec, message: "must be exactly one C record for this W Record, \(wRec.cRecs.count) C records supplied")
                }
                

            }
        }
    }
    
    func checkCRecTotal(cRec: CRecord, qRecList: [QRecord], cRecFieldName: String, qRecFieldName: String, CRecDisplayName: String, QRecDisplayName: String)
    {
        if let cRecTotalField = cRec.findField(byName:cRecFieldName)
        {
            if let cRecTotal = Int(cRecTotalField.value)
            {
                var qRecTotal = 0
                
                for currQRec in qRecList
                {
                    if let currAmount = currQRec.findField(byName: qRecFieldName)
                    {
                        if let qRecValue = Int(currAmount.value)
                        {
                            qRecTotal += qRecValue
                        }
                    }
                }
                
                if cRecTotal != qRecTotal
                {
                    addErrorMessage(record: cRec, message: "C Record expects \(CRecDisplayName) of \(cRecTotal), but total of Q record \(QRecDisplayName) is \(qRecTotal)")
                }
            }
        }
    }
    
    func checkPayersName()
    {
        if (self.openingTRec != nil)
        {
            for wRec in self.openingTRec!.wRecs
            {
                if let WRecPRBreporting = wRec.findField(byName: "WANameLine1")
                {
                    for qRec in wRec.qRecs
                    {
                        if let QRecPRBReporting = qRec.findField(byName: "payersName")
                        {
                            if WRecPRBreporting.value == QRecPRBReporting.value && WRecPRBreporting.value != ""
                            {
                                addErrorMessage(record: qRec, message: "Payers name in Q record must be different from Withholding Agent's Name in W record on line \(wRec.spreadsheetLine), otherwise Q record Payers Name should be blank")
                            }
                        }
                    }
                }
            }
        }
    }

    func checkMatchingFieldsInQandWRecords(wRecfield: String, qRecfield: String, fieldDisplayName: String)
    {
        if (self.openingTRec != nil)
        {
            for wRec in self.openingTRec!.wRecs
            {
                if let WRecField = wRec.findField(byName: wRecfield)
                {
                    for qRec in wRec.qRecs
                    {
                        if let QRecField = qRec.findField(byName: qRecfield)
                        {
                            if WRecField.value != QRecField.value
                            {
                                addErrorMessage(record: qRec, message: "Q Record \(fieldDisplayName) does not match that of parent W record on line \(wRec.spreadsheetLine)")
                            }
                        }
                    }
                }
            }
        }
    }
    
    func checkRecordsAreSequential()
    {
        var expectedSeqNum = 1;
        
        for record in self.recordList
        {
            let field = record.findField(byName:"recSeqNum")
            
            if field != nil
            {
                if let currSeqNum = Int(field!.value)
                {
                    if currSeqNum != expectedSeqNum
                    {
                        addErrorMessage(record: record, message: "record sequence number is not sequential")
                    }
                    
                    expectedSeqNum = currSeqNum+1
                }
            }
        }
    }
    
    func checkRecordStructure()
    {
        if (self.openingTRec == nil)
        {
            self.crossRecordErrors += "No T Record found\n"
        }
        else
        {
            if self.openingTRec!.wRecs.count == 0
            {
                self.crossRecordErrors += "No W Records found\n"
            }
            else
            {
                for wRec in self.openingTRec!.wRecs
                {
                    if wRec.qRecs.count == 0
                    {
                        addErrorMessage(record: wRec, message: "no Q Records found for W Record")
                    }
                    
                    if wRec.cRecs.count == 0
                    {
                        addErrorMessage(record: wRec, message: "no C Records found for W Record")
                    }
                }
            }
            
            if self.openingTRec!.fRecs.count == 0
            {
                self.crossRecordErrors += "No F Records found"
            }
        }
    }
    
    func buildRecordStructure()
    {
     
        for record in self.recordList
        {
            switch record.recordType
            {
            case form1042SConstants.RecordType.T:
                if (self.openingTRec != nil)
                {
                    // error - shoudl only be one T Record
                    self.addErrorMessage(record: record, message: "multiple T records detected")
                }
                else
                {
                    self.openingTRec = record as? TRecord
                }
            case form1042SConstants.RecordType.W:
                if (self.openingTRec == nil)
                {
                    self.addErrorMessage(record: record, message: "encountered W record before T record")
                }
                else
                {
                    self.openingTRec!.wRecs.append(record as! WRecord)
                }
            case form1042SConstants.RecordType.Q:
                // find the last WRecord in the transmission anbd add this Q Record to the end of its list
                let error = addCQRecord(isQRec: true, record: record)
                
                if (error != "")
                {
                    self.addErrorMessage(record: record, message: error)
                }
                
            case form1042SConstants.RecordType.C:
                let error = addCQRecord(isQRec: false, record: record)
                
                if (error != "")
                {
                    self.addErrorMessage(record: record, message: error)
                }
            case form1042SConstants.RecordType.F:
                if (self.openingTRec == nil)
                {
                    self.addErrorMessage(record: record, message: "encountered F record before T record")
                }
                else
                {
                    self.openingTRec!.fRecs.append(record as! FRecord)
                }


            default:
                break
            }
        }
    }
    
    func addCQRecord(isQRec: Bool, record: record1042S) -> String
    {
        var errorMsg = ""
        
        if self.openingTRec != nil
        {
            if (self.openingTRec!.fRecs.count == 0)
            {
                let numWRecs = self.openingTRec!.wRecs.count
                if (numWRecs > 0)
                {
                    let WRec = self.openingTRec!.wRecs[numWRecs - 1]
                    let numCRecs = WRec.cRecs.count;
                    
                    if (numCRecs == 0)
                    {
                        if (isQRec)
                        {
                            WRec.qRecs.append(record as! QRecord)
                        }
                        else
                        {
                            WRec.cRecs.append(record as! CRecord)
                        }
                    }
                    else
                    {
                        errorMsg = isQRec ? "Q record encountered out of sequence - last W record has been closed out" : "C record encountered out of sequence - last W record has already been closed out"
                    }
                }
                else
                {
                    errorMsg = isQRec ? "Q" : "C";
                    errorMsg += " record encountered out of sequence - no prior W record found"
                }
            }
            else
            {
                errorMsg = isQRec ? "Q" : "C";
                errorMsg += " record encountered out of sequence - transmission has been closed"
            }
        }
        else
        {
            errorMsg = isQRec ? "Q" : "C";
            errorMsg += " record encountered out of sequence - no prior T record found"
        }

        return errorMsg
    }
    
    func findLastWRec() -> record1042S?
    {
        var WRec: WRecord? = nil
        
        if self.openingTRec != nil
        {
            if (self.openingTRec?.fRecs.count == 0)
            {
                let numWRecs = self.openingTRec!.wRecs.count
                if (numWRecs > 0)
                {
                    WRec = self.openingTRec!.wRecs[numWRecs - 1]
                }
            }
        }
        
        return WRec;
    }
    
    
    func addErrorMessage(record: record1042S, message: String)
    {
        self.crossRecordErrors += "Line \(record.spreadsheetLine)"
        
        self.crossRecordErrors += ": \(message)\n"
        
        self.errorList.append(errorItem(fromRecordType: form1042SConstants.RecordType.X, fromSpreadsheetLine: record.spreadsheetLine, fromSpreadsheetColumn:  "", fromAccountNumber: "", fromErrorText: message, fromOriginalText: ""))

    }
    
    
    func aggregateQRecords()
    {
        var outputQRecs: [record1042S] = []
        
        // get a list of unique account numbers (col P)
        let accountNumList = self.getUniqueACNums()
        
        // for each account number
        for currACNum in accountNumList
        {
            // get a list of qrecords for this account
            let acQRecs = getQRecsForAccount(acNum: currACNum)
            
            // get a list of withholding agents for this account (col BP)
            let WAList = getUniqueValuesInQRecSetForField(fieldName: "PWANameLine1", qRecSet: acQRecs)
            
            // for each WA that the AC has
            for currWAName in WAList
            {
                // flter the qrecord set for this withholding agent
//                let WAQRecs = getQRecsForWAandAC(WAName: currWAName, acQRecs)
                let WAQRecs = getQRecsFromSetForFieldNameAndValue(fieldName: "PWANameLine1", fieldVal: currWAName, qRecSet: acQRecs)
                
                // get a list of income codes for this WA-AC (col D)
                let ICList = getUniqueValuesInQRecSetForField(fieldName: "incomeCode", qRecSet: WAQRecs)

                // for each IC-WA-AC
                for currIC in ICList
                {
                    // filter the qrecord set for this Income Code
                    let ICQRecs = getQRecsFromSetForFieldNameAndValue(fieldName: "incomeCode", fieldVal: currIC, qRecSet: WAQRecs)
                    
                    // get a list of C3 exemption codes (col I)
                    let C3ExList = getUniqueValuesInQRecSetForField(fieldName: "chap3ExemptCode", qRecSet: ICQRecs)
                    
                    for currC3ExemptCode in C3ExList
                    {
                        // filter the qrecord set for this Chapter 3 Exemption Code
                        let C3ExQRecs = getQRecsFromSetForFieldNameAndValue(fieldName: "chap3ExemptCode", fieldVal: currC3ExemptCode, qRecSet: ICQRecs)

                        // If there's more than one record for this combination of AC num, WA name, Income code and C3 exempt code, then sum the income and withholding
                        if (C3ExQRecs.count > 1)
                        {
                            // sum the gross income (col E)
                            let totalGrossIncome = sumFieldValuesinQRecSet(qRecSet: C3ExQRecs, fieldName: "grossIncome")

                            // sum the net income (col G)
                            let totalNetIncome = sumFieldValuesinQRecSet(qRecSet: C3ExQRecs, fieldName: "netIncome")

                            // sum the withholding by other agents (col AE)
                            let totalWithheld = sumFieldValuesinQRecSet(qRecSet: C3ExQRecs, fieldName: "withholdingOtherAgents")

                            // sum the total withholding credit (col AF)
                            let totalWithholdingCredit = sumFieldValuesinQRecSet(qRecSet: C3ExQRecs, fieldName: "totalWithholdingCredit")

                            
                            // modify the values in the first Qrec in the list - this will be added to the output
                            C3ExQRecs[0].setFieldValue(byName: "grossIncome", withValue: String(totalGrossIncome))
                            C3ExQRecs[0].setFieldValue(byName: "netIncome", withValue: String(totalNetIncome))
                            C3ExQRecs[0].setFieldValue(byName: "withholdingOtherAgents", withValue: String(totalWithheld))
                            C3ExQRecs[0].setFieldValue(byName: "totalWithholdingCredit", withValue: String(totalWithholdingCredit))
                        }
                        
                        // add the first element to the output list
                        outputQRecs.append(C3ExQRecs[0])
                    }
                }
            }
        }
        
        self.recordList = outputQRecs
    }
    
    func getUniqueACNums() -> [String]
    {
        var ACNums: [String] = []
        var count: Int = 0
        for currRec in self.recordList
        {
            if (currRec.recordType == form1042SConstants.RecordType.Q)
            {
                let acNumField = currRec.findField(byName: "recipACNum")
                
                if(acNumField!.value != "")
                {
                    ACNums.append(acNumField!.value)
                }
                
                count = count+1
            }
        }
        
        let unique = Array(Set(ACNums)).sorted()
        
        return unique
    }
    
    func getQRecsForAccount(acNum: String) -> [record1042S]
    {
        var acQRecs:[record1042S] = []
        for currRec in self.recordList
        {
            if (currRec.recordType == form1042SConstants.RecordType.Q)
            {
                let currACNumField = currRec.findField(byName: "recipACNum")
                
                if (acNum == currACNumField!.value)
                {
                    acQRecs.append(currRec)
                }
            }
        }
        return acQRecs;
    }
    
//    func getUniqueWithholdingAgentsInQRecSet(qRecSet: [record1042S]) -> [String]
//    {
//        var withholdingAgentList: [String] = []
//        
//        for currQRec in qRecSet
//        {
//            let currWA = currQRec.findField(byName: "PWANameLine1")
//            
//            withholdingAgentList.append(currWA!.value)
//        }
//        
//        let unique = Array(Set(withholdingAgentList))
//        return unique
//    }
    
//    func getQRecsForWAandAC(WAName: String, qRecSet: [record1042S]) -> [record1042S]
//    {
//        var WAQRecs:[record1042S] = []
//        for currRec in qRecSet
//        {
//            let currWAField = currRec.findField(byName: "PWANameLine1")
//
//            if (WAName == currWAField!.value)
//            {
//                WAQRecs.append(currRec)
//            }
//        }
//        return WAQRecs;
//
//    }
    
    func getQRecsFromSetForFieldNameAndValue(fieldName: String, fieldVal: String, qRecSet: [record1042S]) -> [record1042S]
    {
        var QRecSubSet:[record1042S] = []
        for currRec in qRecSet
        {
            let currField = currRec.findField(byName: fieldName)
            
            if (fieldVal == currField!.value)
            {
                QRecSubSet.append(currRec)
            }
        }
        return QRecSubSet;
    }
    
    
    func getUniqueValuesInQRecSetForField(fieldName: String, qRecSet: [record1042S]) -> [String]
    {
        var valList: [String] = []
        
        for currQRec in qRecSet
        {
            let currWA = currQRec.findField(byName: fieldName)
            
            valList.append(currWA!.value)
        }
        
        let unique = Array(Set(valList))
        return unique
    }
    
    func  sumFieldValuesinQRecSet(qRecSet: [record1042S], fieldName: String) -> Int
    {
        var total:Int = 0
        for currQRec in qRecSet
        {
            let field = currQRec.findField(byName: fieldName)
            
            total += Int(field!.value)!
        }
        
        return total;
    }
    
    
    func SaveErrorCSV(filePath: String, postID: String = "", origCell: String = "", impCell: String = "")
    {
        let (offsetCol, offsetRow) = self.getOffset(origCell: origCell, impCell: impCell);
        
        var CSVContents = "Post ID,Record,Line,Column,Account,Error,Original submission,Suggested correction\n"

        for error in self.errorList
        {
            var adjustedSheetLine = error.spreadsheetLine
            var adjustedSheetCol = error.spreadsheetColumn

            if (error.recordType == form1042SConstants.RecordType.Q)
            {
                // Only adjust references for Q records (because of the additional columns)
                adjustedSheetLine = error.spreadsheetLine + offsetRow
                adjustedSheetCol = self.getAdjustedSheetCol(origCol: error.spreadsheetColumn, offset: offsetCol)
            }

            CSVContents += "\(postID),\(error.recordType),\(adjustedSheetLine),\(adjustedSheetCol),\(error.accountNumber), \(self.replace_commas(inputText: error.errorText)), \(self.replace_commas(inputText: error.originalText)),\n";
        }
        
        let fileURL = URL(fileURLWithPath: filePath);
        //writing
        do {
            try CSVContents.write(to: fileURL, atomically: false, encoding: .utf8)
        }
        catch {/* error handling here */}
    }
    
    func replace_commas(inputText: String) -> String
    {
        let outputText = inputText.replacingOccurrences(of: ",", with: "")
        
        return outputText
    }
    
    func getOffset(origCell: String, impCell: String) -> (Int, Int)
    {
        var offsetCol = 0
        var offsetRow = 0
        
        let (origCol, origRow) = self.getCellComponents(cell: origCell)
        let (impCol, impRow) = self.getCellComponents(cell: impCell)

        // col string will be single character
        let oChar = origCol[origCol.index(origCol.startIndex, offsetBy: 0)]
        let iChar = impCol[impCol.index(impCol.startIndex, offsetBy: 0)]
        offsetCol = self.getColOffset(origCol: oChar, impCol: iChar)
        offsetRow = impRow-origRow
        
        return (offsetCol, offsetRow)
    }
    
    func getCellComponents(cell: String) -> (String, Int)
    {
        var col = ""
        var row = 0
        
        let components = cell.components(separatedBy: ":")
        
        if (components.count == 2)
        {
            col = components[0]
            row = Int(components[1])!
        }
            
            
        return (col, row)
    }
    
    func getColOffset(origCol: Character, impCol: Character) -> Int
    {
        let oAscii: Int = Int(origCol.asciiValue!)
        let iAscii: Int = Int(impCol.asciiValue!)
        
        let offset = iAscii - oAscii
        
        return Int(offset)
    }
    
    func getAdjustedSheetCol(origCol: String, offset: Int) -> String
    {
        var adjustedCol = ""
        let cellArray = self.getCellArray()
        let origColUpper = origCol.uppercased()
        
        let matchIndexes = cellArray.indices.filter { cellArray[$0] == origColUpper }
        
        if matchIndexes.count == 1
        {
            let adjustedColIndex = matchIndexes[0] - offset
            
            if (adjustedColIndex >= 0 && adjustedColIndex < cellArray.count)
            {
                adjustedCol = cellArray[adjustedColIndex]
            }
            else
            {
                adjustedCol = "!"
            }
        }
        
        
        return adjustedCol
    }
    
    func getCellArray() -> [String]
    {
        var cellArray:[String] = []
        let atoz = "A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z"
        let atozList = atoz.split(separator: ",")
        
        for index in 0...675
        {
            let x = index/26
            let r = index % 26
            var currColString = ""
            
            
            if (index < 26)
            {
                currColString = String(atozList[r])
            }
            else
            {
                currColString = "\(atozList[x-1])\(atozList[r])"
            }
            
            cellArray.append(currColString)
        }
        
        return cellArray
    }
    
    // it's not vital tht UFIs are sequential, but this may help catch when we've produced an initial 1042 report and have taken out a few lines just before submission - would be best if submitted UFIs are sequential in this case
    func checkUFIsAreSequential()
    {
        var expectedUFINum = 1;
        var UFIerrorList: [errorItem] = []
    
        for record in self.recordList
        {
            if (record.recordType == form1042SConstants.RecordType.Q)
            {
                let ufi = record.findField(byName: "uniqueFormIdentifier")
                
                if ufi != nil
                {
                    if let currUFINum = Int(ufi!.value)
                    {
                        if currUFINum != expectedUFINum
                        {
                            record.addErrorMessage(message: "record Unique Field ID number is not sequential", theField: ufi)
                            UFIerrorList.append(contentsOf: record.errorList)
                            self.formValid = false;
                        }
                        
                        expectedUFINum = currUFINum+1
                    }
                }
            }
        }
        
        self.errorList.append(contentsOf: UFIerrorList)
    }

}
