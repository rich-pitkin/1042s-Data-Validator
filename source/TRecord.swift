//
//  TRecord.swift
//  1042S Checker
//
//  Created by Richard Pitkin on 31/01/2019.
//  Copyright © 2019 TConsult Ltd. All rights reserved.
//

import Foundation

class TRecord : record1042S
{
    var wRecs: [WRecord] = []
    var fRecs: [FRecord] = []
    
    init(line: Int)
    {
        super.init(line: line, name: "T Record", type: form1042SConstants.RecordType.T)
        
        self.wRecs = []
        self.fRecs = []
        
        self.fieldList.append( recordField1042S(fromName: "recordType", fromStart: 1, fromEnd: 1, fromLength: 1, fromValidation: "^T$", fromValidationReq: "Must be T", fromSpreadsheetColumn: "A") )
        self.fieldList.append( recordField1042S(fromName: "taxYear", fromStart: 2, fromEnd: 5, fromLength: 4, fromValidation: "^[0-9]*$", fromValidationReq: "Numeric only", fromSpreadsheetColumn: "B") ) // 4 digit tax year - numeric only
        self.fieldList.append( recordField1042S(fromName: "transmitterTIN", fromStart: 6, fromEnd: 14, fromLength: 9, fromValidation: "^(?=[0-9]{9}$)[0-9]*", fromValidationReq: "must be 9 digit numeric only, no blanks hyphens or alphas or TINS consisting of the same digits", fromSpreadsheetColumn: "C"))
        self.fieldList.append( recordField1042S(fromName: "transmitterName", fromStart: 15, fromEnd: 54, fromLength: 40, fromValidation: ".*\\S", fromValidationReq:"must not be blank", fromSpreadsheetColumn: "D"))
        self.fieldList.append( recordField1042S(fromName: "tranmitterAddr", fromStart: 55, fromEnd: 94, fromLength: 40, fromValidation: ".*\\S", fromValidationReq:"must not be blank", fromSpreadsheetColumn: "E"))
        self.fieldList.append( recordField1042S(fromName: "city", fromStart: 95, fromEnd: 114, fromLength: 20, fromValidation: ".*\\S", fromValidationReq:"must not be blank", fromSpreadsheetColumn: "F"))
        self.fieldList.append( recordField1042S(fromName: "stateCode", fromStart: 115, fromEnd: 116, fromLength: 2, fromValidation: "^[A-Z]*$", fromValidationReq: "upper case Alphabetic only", fromRequired: false, fromSpreadsheetColumn: "G")) // only requred if a US transmitter - i.e. if country code is blank (or US probably)
        self.fieldList.append( recordField1042S(fromName: "provinceCode", fromStart: 117, fromEnd: 118, fromLength: 2, fromValidation: "^[A-Z]*$", fromValidationReq: "upper case Alphabetic only", fromRequired: false, fromSpreadsheetColumn: "H")) // only required if CA country codex
        self.fieldList.append( recordField1042S(fromName: "countryCode", fromStart: 119, fromEnd: 120, fromLength: 2, fromValidation: "^[A-Z]*$", fromValidationReq: "upper case Alphabetic only", fromRequired: false, fromSpreadsheetColumn: "I")) // only required if foriegn transmitter - must not be U.S.
        self.fieldList.append( recordField1042S(fromName: "zipCode", fromStart: 121, fromEnd: 129, fromLength: 9, fromValidation: "^[A-Z0-9 ]*$", fromValidationReq: "Alphanumeric only", fromSpreadsheetColumn: "J")) // if US, then numeric chars, else alpha numeric
        self.fieldList.append( recordField1042S(fromName: "contactName", fromStart: 130, fromEnd: 169, fromLength: 40, fromSpreadsheetColumn: "K"))
        self.fieldList.append( recordField1042S(fromName: "contactTel", fromStart: 170, fromEnd: 189, fromLength: 20, fromValidation: "^[0-9 ]*$", fromValidationReq: "numeric only - omit hyphens", fromSpreadsheetColumn: "L")) // omit hyphens, numeric only?
        self.fieldList.append( recordField1042S(fromName: "TCC", fromStart: 190, fromEnd: 194, fromLength: 5, fromValidation: "22[A-Za-z0-9 ]*$", fromValidationReq: "Alphanumeric only. Must start with 22", fromSpreadsheetColumn: "M")) // alphnumeic
        self.fieldList.append( recordField1042S(fromName: "testIndicator", fromStart: 195, fromEnd: 198, fromLength: 4, fromValidation: "^TEST$|^$", fromValidationReq: "may be \"TEST\" or blank only", fromRequired: false, fromSpreadsheetColumn: "N")) // TEST or nothing
        self.fieldList.append( recordField1042S(fromName: "PYInd", fromStart: 199, fromEnd: 199, fromLength: 1, fromValidation: "^P$|^$", fromValidationReq: "may be \"P\" or blank only", fromRequired: false, fromSpreadsheetColumn: "O")) // P or nothing
        self.fieldList.append( recordField1042S(fromName: "reserved1", fromStart: 200, fromEnd: 1010, fromLength: 811, fromValidation: "^$", fromValidationReq: "must be blank", fromRequired: false, fromSpreadsheetColumn: "P")) // must be blank
        self.fieldList.append( recordField1042S(fromName: "recSeqNum", fromStart: 1011, fromEnd: 1018, fromLength: 8, fromValidation: "^(?=[0-9]{8}$)0*[1-9][0-9]*", fromValidationReq: "must be 8 digit zero padded integer (and not zero)", fromSpreadsheetColumn: "Q")) // numeric, must be right justified with zeroes e.g. 00000001 (Regex uses a lookahead to match exat string length - https://oreil.ly/2Mzq431)
        //        self.fieldList.append( recordField1042S(fromName: "recSeqNum", fromStart: 1011, fromEnd: 1018, fromLength: 8, fromValidation: "^{8}$", fromValidationReq: "must be 8 digit zero padded integer
        self.fieldList.append( recordField1042S(fromName: "CRLF", fromStart: 1019, fromEnd: 1020, fromLength: 2, fromRequired: false, fromSpreadsheetColumn: "R")) // blanks or CR/LF characters
        self.setFieldIndexes()
        
    }
    
    
    override func fieldValidation() -> Bool
    {
        var valid = super.fieldValidation()
        
        // now check specific validation rules
        
        // Check TIN does not consist all of same digits
        if checkTIN(fieldName: "transmitterTIN") == false
        {
            valid = false
        }
        
        // warn if puctuation in transmitter name and address
        let checkPuncList = ["transmitterName", "tranmitterAddr", "city", "contactName"]
        
        for field in checkPuncList
        {
            if checkPunctuation(fieldName: field) == false
            {
                valid = false
            }
        }
        
        // check country code against the list, state code and province code
        if crossValidateCountryStateProvinceZipCodes(country: "countryCode", state: "stateCode", province: "provinceCode", zip: "zipCode", allowUS: true) == false
        {
            valid = false
        }
        
        
        return valid
    }
    
}
