//
//  WRecord.swift
//  1042S Checker
//
//  Created by Richard Pitkin on 31/01/2019.
//  Copyright © 2019 TConsult Ltd. All rights reserved.
//

import Foundation

class WRecord : record1042S
{
    var qRecs: [QRecord] = []
    var cRecs: [CRecord] = []
    
    init(line: Int)
    {
        super.init(line: line, name: "W Record", type: form1042SConstants.RecordType.W)
        
        self.fieldList.append( recordField1042S(fromName: "recordType", fromStart: 1, fromEnd: 1, fromLength: 1,
                                                fromValidation: "^W$", fromValidationReq: "Must be W", fromSpreadsheetColumn: "A") )
        self.fieldList.append( recordField1042S(fromName: "returnTypeInd", fromStart: 2, fromEnd: 2, fromLength: 1,
                                                fromValidation: "^1|0$", fromValidationReq: "Must be 0 (Original) or 1 (Amended)", fromSpreadsheetColumn: "B") )
        self.fieldList.append( recordField1042S(fromName: "ProRataBasisReporting", fromStart: 3, fromEnd: 3, fromLength: 1,
                                                fromValidation: "^1|0$", fromValidationReq: "Must be 0 (Not Pro Rata) or 1 (Pro Rata Basis Reporting)", fromSpreadsheetColumn: "C") )
        self.fieldList.append( recordField1042S(fromName: "WAEIN", fromStart: 4, fromEnd: 12, fromLength: 9, fromValidation: "^(?=[0-9]{9}$)[0-9]*", fromValidationReq: "must be 9 digit numeric only, no blanks hyphens or alphas or TINS consisting of the same digits", fromSpreadsheetColumn: "D"))
        self.fieldList.append( recordField1042S(fromName: "WAEINInd", fromStart: 13, fromEnd: 13, fromLength: 1,
                                                fromValidation: "^2|1|0$", fromValidationReq: "Must be 0 (EIN), 1 (QI-EIN, WP-EIN, WT-EIN) or 2 (NQI-EIN)", fromSpreadsheetColumn: "E") )
        self.fieldList.append( recordField1042S(fromName: "WANameLine1", fromStart: 14, fromEnd: 53, fromLength: 40, fromValidation: ".*\\S", fromValidationReq:"must not be blank", fromSpreadsheetColumn: "F"))
        self.fieldList.append( recordField1042S(fromName: "WANameLine2", fromStart: 54, fromEnd: 93, fromLength: 40, fromRequired: false, fromSpreadsheetColumn: "G"))
        self.fieldList.append( recordField1042S(fromName: "WANameLine3", fromStart: 94, fromEnd: 133, fromLength: 40, fromRequired: false, fromSpreadsheetColumn: "H"))
        self.fieldList.append( recordField1042S(fromName: "WAStreetLine1", fromStart: 134, fromEnd: 173, fromLength: 40, fromValidation: ".*\\S", fromValidationReq:"must not be blank", fromSpreadsheetColumn: "I"))
        self.fieldList.append( recordField1042S(fromName: "WAStreetLine2", fromStart: 174, fromEnd: 213, fromLength: 40, fromRequired: false, fromSpreadsheetColumn: "J"))
        self.fieldList.append( recordField1042S(fromName: "WACity", fromStart: 214, fromEnd: 253, fromLength: 40, fromSpreadsheetColumn: "K"))
        self.fieldList.append( recordField1042S(fromName: "WAStateCode", fromStart: 254, fromEnd: 255, fromLength: 2, fromValidation: "^[A-Z]*$", fromValidationReq: "upper case Alphabetic only", fromRequired: false, fromSpreadsheetColumn: "L")) // only requred if a US transmitter - i.e. if country code is blank (or US probably)
        self.fieldList.append( recordField1042S(fromName: "WAProvinceCode", fromStart: 256, fromEnd: 257, fromLength: 2, fromValidation: "^[A-Z]*$", fromValidationReq: "upper case Alphabetic only", fromRequired: false, fromSpreadsheetColumn: "M")) // only required if CA country codex
        self.fieldList.append( recordField1042S(fromName: "WACountryCode", fromStart: 258, fromEnd: 259, fromLength: 2, fromValidation: "^[A-Z]*$", fromValidationReq: "upper case Alphabetic only", fromRequired: false, fromSpreadsheetColumn: "N")) // only required if foriegn transmitter - must not be U.S.
        self.fieldList.append( recordField1042S(fromName: "WAZipCode", fromStart: 260, fromEnd: 268, fromLength: 9, fromValidation: "^[A-Z0-9 ]*$", fromValidationReq: "Alphanumeric only", fromSpreadsheetColumn: "O")) // if US, then numeric chars, else alpha numeric
        self.fieldList.append( recordField1042S(fromName: "taxYear", fromStart: 269, fromEnd: 272, fromLength: 4, fromValidation: "^[0-9]*$", fromValidationReq: "Numeric only", fromSpreadsheetColumn: "P") ) // 4 digit tax year - numeric only
        self.fieldList.append( recordField1042S(fromName: "WAContactName", fromStart: 273, fromEnd: 317, fromLength: 45, fromValidation: ".*\\S", fromValidationReq:"must not be blank", fromSpreadsheetColumn: "Q"))
        self.fieldList.append( recordField1042S(fromName: "WADeptTitle", fromStart: 318, fromEnd: 362, fromLength: 45, fromValidation: ".*\\S", fromValidationReq:"must not be blank", fromSpreadsheetColumn: "R"))
        self.fieldList.append( recordField1042S(fromName: "WAContactTel", fromStart: 363, fromEnd: 382, fromLength: 20, fromValidation: "^[0-9 ]*$", fromValidationReq: "numeric only - omit hyphens", fromSpreadsheetColumn: "S")) // omit hyphens, numeric only?
        self.fieldList.append( recordField1042S(fromName: "fileReturnInd", fromStart: 383, fromEnd: 383, fromLength: 1,
                                                fromValidation: "^1|0$", fromValidationReq: "Must be 0 (Will be filing) or 1 (will not be filing)", fromSpreadsheetColumn: "T") )
        self.fieldList.append( recordField1042S(fromName: "withholdingInd", fromStart: 384, fromEnd: 384, fromLength: 1,
                                                fromValidation: "^3|4$", fromValidationReq: "Must be 3 (reporting under Chapter 3) or 1 (reporting under Chapter 4)", fromSpreadsheetColumn: "U") )
        self.fieldList.append( recordField1042S(fromName: "WAGIIN", fromStart: 385, fromEnd: 403, fromLength: 19, fromSpreadsheetColumn: "V"))
        self.fieldList.append( recordField1042S(fromName: "reserved1", fromStart: 404, fromEnd: 532, fromLength: 129, fromValidation: "^$", fromValidationReq: "must be blank", fromRequired: false, fromSpreadsheetColumn: "W")) // must be blank
        self.fieldList.append( recordField1042S(fromName: "WAChap3StatusCode", fromStart: 533, fromEnd: 534, fromLength: 2, fromValidation: "^(?=[0-9]{2}$)0*[1-9][0-9]*", fromValidationReq: "must be 2 digit zero padded integer (and not zero)", fromSpreadsheetColumn: "X"))
        self.fieldList.append( recordField1042S(fromName: "WAChap4StatusCode", fromStart: 535, fromEnd: 536, fromLength: 2, fromValidation: "^(?=[0-9]{2}$)0*[1-9][0-9]*", fromValidationReq: "must be 2 digit zero padded integer (and not zero)", fromSpreadsheetColumn: "Y"))
        self.fieldList.append( recordField1042S(fromName: "reserved2", fromStart: 537, fromEnd: 809, fromLength: 273, fromValidation: "^$", fromValidationReq: "must be blank", fromRequired: false, fromSpreadsheetColumn: "Z")) // must be blank
        self.fieldList.append( recordField1042S(fromName: "amendReturnInd", fromStart: 810, fromEnd: 810, fromLength: 1, fromValidation: "G|C|^$", fromValidationReq: "must be G (one step or first of a two step amended return, C (second part of a two step return), or blank", fromRequired: false, fromSpreadsheetColumn: "AA"))
        self.fieldList.append( recordField1042S(fromName: "WAForeignTIN", fromStart: 811, fromEnd: 832, fromLength: 22, fromRequired: false, fromSpreadsheetColumn: "AB"))
        self.fieldList.append( recordField1042S(fromName: "withholdingSubsequentYear", fromStart: 833, fromEnd: 833, fromLength: 1, fromValidation: "^1$|^$", fromValidationReq: "Must be blank or 1 (Amended)", fromRequired: false, fromSpreadsheetColumn: "AC"))
        self.fieldList.append( recordField1042S(fromName: "revisedReporting", fromStart: 834, fromEnd: 834, fromLength: 1, fromValidation: "^1$|^$", fromValidationReq: "Must be blank or 1 (Amended)", fromRequired: false, fromSpreadsheetColumn: "AD"))
        self.fieldList.append( recordField1042S(fromName: "reserved3", fromStart: 835, fromEnd: 1010, fromLength: 176, fromValidation: "^$", fromValidationReq: "must be blank", fromRequired: false, fromSpreadsheetColumn: "AE")) // must be blank
        self.fieldList.append( recordField1042S(fromName: "recSeqNum", fromStart: 1011, fromEnd: 1018, fromLength: 8, fromValidation: "^(?=[0-9]{8}$)0*[1-9][0-9]*", fromValidationReq: "must be 8 digit zero padded integer (and not zero)", fromSpreadsheetColumn: "AF"))
        self.fieldList.append( recordField1042S(fromName: "CRLF", fromStart: 1019, fromEnd: 1020, fromLength: 2, fromRequired: false, fromSpreadsheetColumn: "AG")) // blanks or CR/LF characters
        
        self.setFieldIndexes()
    }
    
    override func fieldValidation() -> Bool
    {
        var valid =  super.fieldValidation()
        
        // W Record specific validation
        if checkTIN(fieldName: "WAEIN") == false
        {
            valid = false
        }
        
        // warn if puctuation in WA name and address
        let checkPuncList = ["WANameLine1", "WANameLine2", "WANameLine3", "WAStreetLine1", "WAStreetLine2", "WAStreetLine3"]
        
        for field in checkPuncList
        {
            if checkPunctuation(fieldName: field) == false
            {
                valid = false
            }
        }
        
        // check country code against the list, state code and province code
        if crossValidateCountryStateProvinceZipCodes(country: "WACountryCode", state: "WAStateCode", province: "WAProvinceCode", zip: "WAZipCode", allowUS: true) == false
        {
            valid = false
        }
        
        
        let C3code = self.findField(byName: "WAChap3StatusCode")
        let C4code = self.findField(byName: "WAChap4StatusCode")
        
        // check C3 and C4 status codes against the lists
        if form1042SConstants.WAChap3StatusCodes.contains(C3code!.value) == false
        {
            self.addErrorMessage(message: "supplied Chapter 3 status code \(C3code!.value) is not in the list of valid values", theField: C3code)
            valid = false
        }


        if form1042SConstants.WAChap3StatusCodes.contains(C4code!.value) == false
        {
            self.addErrorMessage(message: "supplied Chapter 4 status code \(C4code!.value) is not in the list of valid values", theField: C4code)
            valid = false
        }

        
        
        // check amended return indicator against return type indicator
        if self.checkAmendmentNumAgainstReturnType() == false
        {
            valid = false
        }
        //        let RTInd = self.findField(byName: "returnTypeInd")
        //        let ARInd = self.findField(byName: "amendReturnInd")
        //
        //        if RTInd != nil && ARInd != nil
        //        {
        //            if RTInd!.value == "0" && ARInd!.value != ""
        //            {
        //                // original record should not have an Amended return type
        //                self.errorList += "Error: Line \(self.spreadsheetLine): mismatch between returnTypeInd and amendReturnInd fields. Original submission should not have an amended return type code\n"
        //                valid = false
        //
        //            }
        //            else if RTInd!.value == "1" && (ARInd!.value != "G" && ARInd!.value != "C")
        //            {
        //                // amended record should have a G or C in the amended return type
        //                self.errorList += "Error: Line \(self.spreadsheetLine): mismatch between returnTypeInd and amendReturnInd fields. Amended submission should have a valid amended return type code\n"
        //                valid = false
        //            }
        //        }
        
        return valid
    }
}
