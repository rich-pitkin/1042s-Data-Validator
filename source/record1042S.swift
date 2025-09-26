//
//  record1042S.swift
//  1042S Chekcer
//
//  Created by Richard Pitkin on 31/01/2019.
//  Copyright © 2019 TConsult Ltd. All rights reserved.
//

import Foundation

class record1042S
{
    var fieldList: [recordField1042S] = []
    var recordName: String
    var recordType: form1042SConstants.RecordType
    var errorList: [errorItem] = []
    var spreadsheetLine: Int
    var suppressPadding: Bool
    var accountNumber: String = ""
    
    init(line: Int, name: String, type: form1042SConstants.RecordType)
    {
        self.recordName = name
        self.spreadsheetLine = line
        self.recordType = type
        self.suppressPadding = false
    }
    
    func loadRec(fields: [String], suppressPadding: Bool)->record1042S
    {
        self.suppressPadding = suppressPadding
        // check if the number of records supplied matches the number expected
        let fieldsSupplied = fields.count
        let fieldsExpected = self.fieldList.count
        
        let valid = self.checkFieldCount(numSupplied: fieldsSupplied, numExpected: fieldsExpected)
        
        if (valid)
        {
            // load up the data
            for fieldIndex in 0...fieldsSupplied-1
            {
                self.fieldList[fieldIndex].value = fields[fieldIndex]
            }
            
            // validate the fields within the record
            _ = self.fieldValidation()
            
        }
        
        return self
    }
    
    func checkFieldCount(numSupplied: Int, numExpected: Int) -> Bool
    {
        if (numSupplied != numExpected)
        {
            self.addErrorMessage(message: "mismatch in number of fields supplied for \(self.recordName). \(numSupplied) fields supplied, but \(numExpected) expected")
            //            self.errorList += "Error: Line \(self.spreadsheetLine): mismatch in number of fields supplied for \(self.recordName). \(numSupplied) fields supplied, but \(numExpected) expected\n"
            
            return false
        }
        
        return true
    }
    
    func fieldValidation() -> Bool
    {
        var valid = true
        
        for currField in self.fieldList
        {
            
            // check lengths of values fit in allocated space
            if (currField.value.count > currField.length)
            {
                self.addErrorMessage(message: "Data exceeds allocated field length for column \(currField.ssColName) - Max \(currField.length) characters", theField: currField)
                //                self.errorList += "Error: Line \(self.spreadsheetLine): Data exceeds allocated field length for column \(currField.name)\n"
                valid = false
            }
            
            if (currField.value.count == 0 && currField.required)
            {
                self.addErrorMessage(message: "Required field \(currField.ssColName) has no data", theField:currField)
                //                self.errorList += "Error: Line \(self.spreadsheetLine): Required field \(currField.name) has no data\n"
                valid = false
            }
            
            // check values contain correct type of data
            if (currField.validationRule != "")
            {
                
                let matchedRange = currField.value.range(of: currField.validationRule, options: .regularExpression)
                
                if (matchedRange == nil)
                {
                    var invalidChars = getInvalidCharacters(matchString: currField.value, regexpattern: currField.validationRule)
                    if invalidChars.isEmpty == false
                    {
                        invalidChars = " - Invalid characters found: \(invalidChars)"
                    }
                    
                    self.addErrorMessage(message: "field \(currField.ssColName): \(currField.validationRequirements) \(invalidChars)", theField: currField)
                    //                    self.errorList += "Error: Line \(self.spreadsheetLine), Col \(currField.startPos): field \(currField.name): \(currField.validationRequirements)\n"
                    valid = false
                }
            }
            
        }
        
        return valid
    }
    
    func crossValidateCountryStateProvinceZipCodes(country: String, state: String, province: String, zip: String, allowUS :  Bool = false) -> Bool
    {
        var valid = true
        
        // check state code against the list
        if self.checkFieldAgainstList(fieldName: state, list: form1042SConstants.stateCodes, message: "must contain a valid state code") == false
        {
            valid = false
        }
        
        // check provice code against the list
        if self.checkFieldAgainstList(fieldName: province, list: form1042SConstants.provinceCodes, message: "must contain a valid province code") == false
        {
            valid = false
        }

        let ccField = self.findField(byName: country)

        // check country code against the list. Note US is not in the list, but some fields allow US as a valid entry, so allow this check to be overridden
        if (ccField!.value != "US" || allowUS == false)
        {
            if self.checkFieldAgainstList(fieldName: country, list: form1042SConstants.countryCodes, message: "must contain a valid country code") == false
            {
                valid = false
            }
        }
        
        
        // cross field checks
        
        if (ccField != nil)
        {
            let stateField = self.findField(byName: state)
            let provinceField = self.findField(byName: province)
            let zipCodeField = self.findField(byName: zip)
            
            
            if (ccField!.value == "" || ccField!.value == "US") // assumed this is US
            {
                let ccfield_val = (ccField!.value == "") ? "blank" : "US"
                
                if (stateField != nil && provinceField != nil && zipCodeField != nil)
                {
                    // state code must be provided, province code must be blank
                    if stateField!.value == ""
                    {
                        self.addErrorMessage(message: "field \(ccField!.ssColName): State code must be supplied if country code is \(ccfield_val)", theField: ccField)
                        //                        self.errorList += "Error: Line \(self.spreadsheetLine): field \(ccField!.name): State code must be supplied if country code is blank (assumed US)\n"
                        valid = false
                    }
                    
                    if provinceField!.value != ""
                    {
                        self.addErrorMessage(message: "field \(ccField!.ssColName): Province code must be blank if country code is \(ccfield_val)", theField: ccField)
                        //                        self.errorList += "Error: Line \(self.spreadsheetLine): field \(ccField!.name): Province code must be blank if country code is blank (assumed US)\n"
                        valid = false
                    }
                    
                    // post code must be numeric
                    let matchedRange = zipCodeField!.value.range(of:"^[0-9]*$", options: .regularExpression)
                    
                    if (matchedRange == nil)
                    {
                        
                        self.addErrorMessage(message: "field \(ccField!.ssColName): Postcode must only be numeric if country code is \(ccfield_val)", theField: ccField)
                        //                        self.errorList += "Error: Line \(self.spreadsheetLine): field \(ccField!.name): Postcode must only be numeric if country code is blank (assumed US)\n"
                        valid = false
                    }
                    
                }
            }
            else if ccField!.value == "CA"
            {
                // state code must be blank
                // province code must be provided
                
                if stateField!.value != ""
                {
                    self.addErrorMessage(message: "field \(ccField!.ssColName): State code must be blank if country code is CA", theField: ccField)
                    //                    self.errorList += "Error: Line \(self.spreadsheetLine): field \(ccField!.name): State code must be blank if country code is CA\n"
                    valid = false
                }
                
                if provinceField!.value == ""
                {
                    self.addErrorMessage(message: "field \(ccField!.ssColName): Province code must be provided if country code is CA", theField: ccField)
                    //                    self.errorList += "Error: Line \(self.spreadsheetLine): field \(ccField!.name): Province code must be provided if country code is CA\n"
                    valid = false
                }
                
            }
            else
            {
                // state code and province code must be blank
                if stateField!.value != "" || provinceField!.value != ""
                {
                    self.addErrorMessage(message: "field \(ccField!.ssColName): State and province codes must be blank if country code is not US or CA", theField: ccField)
                    //                    self.errorList += "Error: Line \(self.spreadsheetLine): field \(ccField!.name): State and province codes must be blank if country code is not US or CA\n"
                    valid = false
                }
            }
            
        }
        
        return valid
    }
    
    func findField(byName name: String) -> recordField1042S?
    {
        for field in self.fieldList {
            if (field.name == name)
            {
                return field;
            }
        }
        
        return nil;
    }
    
    func setFieldValue(byName name:String, withValue: String)
    {
        for field in self.fieldList {
            if (field.name == name)
            {
                field.value = withValue
                break;
            }
        }
    }
    
    func checkFieldAgainstList(fieldName: String, list: [String], message: String) -> Bool
    {
        let field = self.findField(byName: fieldName)
        
        var matched = false
        
        if (field != nil)
        {
            if (field!.value == "" || list.contains(field!.value))
            {
                matched = true
            }
            else
            {
                self.addErrorMessage(message: "field \(field!.ssColName): \(message)", theField: field)
                //                self.errorList += "Error: Line \(self.spreadsheetLine): field \(field!.name): \(message)\n"
            }
            
        }
        
        return matched
    }
    
    func matchFieldValueAgainstRegExRule(theFieldName name: String, theRule rule: String, theMessage message: String, isWarning warning: Bool = false, mustMatch: Bool = true) -> Bool
    {
        let field = self.findField(byName: name)
        
        var matched = false
        
        if (field != nil)
        {
            let matchedRange = field!.value.range(of: rule, options: .regularExpression)
            
            if (mustMatch && matchedRange == nil) || (!mustMatch && matchedRange != nil)
            {
                //                if warning
                //                {
                //                    self.errorList += "Warning"
                //                }
                //                else
                //                {
                //                    self.errorList += "Error"
                //                }
                
                self.addErrorMessage(message: "field \(field!.ssColName): \(message)", theField: field)
                //                self.errorList += ": Line \(self.spreadsheetLine): field \(field!.name): \(message)\n"
            }
            else{
                matched = true
            }
        }
        
        
        return matched
    }
    
    func checkTIN(fieldName: String) -> Bool
    {
        var valid = true
        if self.matchFieldValueAgainstRegExRule(theFieldName: fieldName, theRule: "^([0-9])\\1*$", theMessage: "TIN must not consist entirely of same digits", mustMatch: false)
        {
            valid = false
        }
        
        return valid
    }
    
    func checkPunctuation(fieldName: String) -> Bool
    {
        var valid = true
        
        if self.matchFieldValueAgainstRegExRule(theFieldName: fieldName, theRule: "^[A-Za-z0-9 -/]*$", theMessage: "Omit punctuation if possible", isWarning: true) == false
        {
            valid = false
        }
        
        return valid
    }
    
    func checkAmendmentNumAgainstReturnType() -> Bool
    {
        var valid = true
        
        let RTInd = self.findField(byName: "returnTypeInd")
        let ARInd = self.findField(byName: "amendReturnInd")
        
        if RTInd != nil && ARInd != nil
        {
            if RTInd!.value == "0" && ARInd!.value != ""
            {
                // original record should not have an Amended return type
                self.addErrorMessage(message: "mismatch between Return Type Indicator and Amended Return Type Indcator fields. Original submission should not have an amended return type code", theField: RTInd)
                //                self.errorList += "Error: Line \(self.spreadsheetLine): mismatch between returnTypeInd and amendReturnInd fields. Original submission should not have an amended return type code\n"
                valid = false
                
            }
            else if RTInd!.value == "1" && (ARInd!.value != "G" && ARInd!.value != "C")
            {
                // amended record should have a G or C in the amended return type
                self.addErrorMessage(message: "mismatch between Return Type Indicator and Amended Return Type Indcator fields. Amended submission should have a valid amended return type code", theField: RTInd)
                //                self.errorList += "Error: Line \(self.spreadsheetLine): mismatch between returnTypeInd and amendReturnInd fields. Amended submission should have a valid amended return type code\n"
                valid = false
            }
        }
        
        return valid
    }
    
    
    
    func addErrorMessage(message: String, theField: recordField1042S? = nil)
    {
        if message.contains("padded") && self.suppressPadding == true
        {
            return;
        }
        
        var errorCol = ""
        var originalText = ""
        if let field = theField
        {
            let SSCol = generateSpreadsheetColumnName(fieldIndex: field.fieldIndex)
            errorCol += "\(SSCol)"
            originalText = field.value
        }
//        errorCell += "\(self.spreadsheetLine)"

        
        //self.errorList += "Cell "+errorCell+": \(message)\n"
        
        self.errorList.append(errorItem(fromRecordType: self.recordType, fromSpreadsheetLine: self.spreadsheetLine, fromSpreadsheetColumn: errorCol, fromAccountNumber: self.accountNumber, fromErrorText: message, fromOriginalText: originalText))
            
//            recordField1042S(fromName: "recordType", fromStart: 1, fromEnd: 1, fromLength: 1, fromValidation: "^Q$", fromValidationReq: "Must be Q", fromSpreadsheetColumn: "A") )
        
    }
    
    func getErrorMessages() -> [String]
    {
        var messages: [String] = []
        
        for error in self.errorList
        {
            let currentMessage = "\(error.recordType) record cell \(error.spreadsheetColumn)\(error.spreadsheetLine): \(error.errorText)"
            messages.append(currentMessage)
        }
        
        return messages
    }
    
    func generateASCIIRecord() -> String
    {
        var recordString = ""
        
        for field in fieldList
        {
            var fieldVal = field.value

            if field.name == "CRLF"
            {
                fieldVal = "\r\n"
            }
            else
            {
            
                if (fieldVal.count < field.length)
                {
                    // need to space pad the value to the correct length
                    fieldVal = fieldVal.padding(toLength: field.length, withPad: " ", startingAt: 0);
                }
            }
            
            recordString += fieldVal
        }
    
        return recordString;
    }
    
    func generateTSVRecord() -> String
    {
        var recordString = ""
        
        for field in fieldList
        {
            var fieldVal = field.value
            
            if field.name == "CRLF"
            {
                fieldVal = "\r\n"
            }
            else
            {
                fieldVal += "\t"
            }
            
            recordString += fieldVal
        }
        
        return recordString;
    }
    
    func loadRecFromASCIILine(recordText: String, suppressPadding: Bool)
    {
        self.suppressPadding = suppressPadding
        
        for field in fieldList
        {
            let zeroIndexStart = field.startPos-1
            
            if zeroIndexStart < recordText.count && field.endPos-1 < recordText.count
            {
                let start = recordText.index(recordText.startIndex, offsetBy: zeroIndexStart)
                let end = recordText.index(start, offsetBy:field.length)
                let range = start..<end
                
                let fieldContents = String(recordText[range])
                field.value = fieldContents.trimmingCharacters(in: NSCharacterSet.whitespaces)
            }
        }
        
        _ = self.fieldValidation()

    }
 
    func generateTSVFieldTitles() -> String
    {
        var TSVFieldTitles = ""
        
        for field in fieldList
        {
            if field.name == "CRLF"
            {
                TSVFieldTitles += "\r\n"
            }
            else
            {
                TSVFieldTitles += field.name + "\t"
            }
        }
        
        return TSVFieldTitles
    }
    
    func setFieldIndexes()
    {
        var fieldIndex = 0
        for field in fieldList
        {
            field.fieldIndex = fieldIndex
            
            fieldIndex += 1
        }
    }
    
    func generateSpreadsheetColumnName(fieldIndex: Int) -> String
    {
        let startingValue = Int(("A" as UnicodeScalar).value)

        var SSCol =  String(Character(UnicodeScalar((fieldIndex % 26) + startingValue)!))

        if (fieldIndex >= 26)
        {
            let firstChar = Character(UnicodeScalar((fieldIndex / 26) + startingValue-1)!)
            SSCol = String(firstChar) + SSCol
        }
        
        return SSCol;
        
    }
    
    func getInvalidCharacters(matchString: String, regexpattern: String) -> String
    {
        let value: NSMutableString = ""
        value.append(matchString)

        // remove first and last chars of pattern as the ^ and $ are not required for this search template
        let start = regexpattern.index(regexpattern.startIndex, offsetBy: 1)
        let end = regexpattern.index(regexpattern.endIndex, offsetBy: -1)
        let range = start..<end
        let regexpatternsub = regexpattern[range]
        
        let regex = try? NSRegularExpression(pattern: String(regexpatternsub))
        regex?.replaceMatches(in: value, range: NSRange(location: 0,length: value.length), withTemplate: "")
        
        return value as String
    }
}
