package main

import (
	"encoding/json"
	"fmt"
	"time"

	"github.com/hyperledger/fabric-contract-api-go/contractapi"
)

// LandRecordContract provides functions for managing land records
type LandRecordContract struct {
	contractapi.Contract
}

// ApprovalStep represents a single approval step in the workflow
type ApprovalStep struct {
	OfficerID    string `json:"officerId"`
	OfficerRole  string `json:"officerRole"`
	Action       string `json:"action"` // forwarded, approved, rejected
	Remarks      string `json:"remarks"`
	Timestamp    string `json:"timestamp"`
	ForwardedTo  string `json:"forwardedTo"`
}

// LandDocument represents a land registration document
type LandDocument struct {
	DocType        string         `json:"docType"`
	ReceiptNumber  string         `json:"receiptNumber"`
	FullName       string         `json:"fullName"`
	Email          string         `json:"email"`
	PhoneNumber    string         `json:"phoneNumber"`
	AadharNumber   string         `json:"aadharNumber"`
	DOB            string         `json:"dob"`
	OwnerName      string         `json:"ownerName"`
	SurveyNumber   string         `json:"surveyNumber"`
	Area           string         `json:"area"`
	Address        string         `json:"address"`
	State          string         `json:"state"`
	City           string         `json:"city"`
	Pincode        string         `json:"pincode"`
	IPFSHash       string         `json:"ipfsHash"`
	Status         string         `json:"status"` // submitted, verified, rejected
	SubmittedAt    string         `json:"submittedAt"`
	VerifiedAt     string         `json:"verifiedAt"`
	VerifiedBy     string         `json:"verifiedBy"`
	VerifierRemarks string        `json:"verifierRemarks"`
	TransactionID  string         `json:"transactionID"`
	PattaID        string         `json:"pattaID"`        // Patta certificate ID (PAT-{receiptNumber})
	PattaIssuedAt  string         `json:"pattaIssuedAt"` // Timestamp when Patta was generated
	ApprovalSteps  []ApprovalStep `json:"approvalSteps"` // Complete approval workflow trail
}

// HistoryRecord represents the history of a document
type HistoryRecord struct {
	TxID      string       `json:"txId"`
	Timestamp string       `json:"timestamp"`
	Document  LandDocument `json:"document"`
}

// InitLedger adds a base set of documents to the ledger (optional)
func (c *LandRecordContract) InitLedger(ctx contractapi.TransactionContextInterface) error {
	fmt.Println("Initializing Land Record Ledger")
	return nil
}

// SubmitDocument allows a citizen to submit a land document
func (c *LandRecordContract) SubmitDocument(ctx contractapi.TransactionContextInterface,
	receiptNumber string, fullName string, email string, phoneNumber string,
	aadharNumber string, dob string, ownerName string, surveyNumber string,
	area string, address string, state string, city string, pincode string,
	ipfsHash string) error {

	// Check if document already exists
	exists, err := c.DocumentExists(ctx, receiptNumber)
	if err != nil {
		return err
	}
	if exists {
		return fmt.Errorf("document with receipt number %s already exists", receiptNumber)
	}

	// Create new document
	document := LandDocument{
		DocType:        "landDocument",
		ReceiptNumber:  receiptNumber,
		FullName:       fullName,
		Email:          email,
		PhoneNumber:    phoneNumber,
		AadharNumber:   aadharNumber,
		DOB:            dob,
		OwnerName:      ownerName,
		SurveyNumber:   surveyNumber,
		Area:           area,
		Address:        address,
		State:          state,
		City:           city,
		Pincode:        pincode,
		IPFSHash:       ipfsHash,
		Status:         "submitted",
		SubmittedAt:    time.Now().Format(time.RFC3339),
		VerifiedAt:     "",
		VerifiedBy:     "",
		VerifierRemarks: "",
		TransactionID:  ctx.GetStub().GetTxID(),
		PattaID:        "",
		PattaIssuedAt:  "",
		ApprovalSteps:  []ApprovalStep{},
	}

	documentJSON, err := json.Marshal(document)
	if err != nil {
		return err
	}

	return ctx.GetStub().PutState(receiptNumber, documentJSON)
}

// VerifyDocument allows a verifier to approve a document
func (c *LandRecordContract) VerifyDocument(ctx contractapi.TransactionContextInterface,
	receiptNumber string, verifierID string, remarks string) error {

	document, err := c.GetDocument(ctx, receiptNumber)
	if err != nil {
		return err
	}

	if document.Status != "submitted" {
		return fmt.Errorf("document is already %s, cannot verify again", document.Status)
	}

	// Update document status
	document.Status = "verified"
	document.VerifiedAt = time.Now().Format(time.RFC3339)
	document.VerifiedBy = verifierID
	document.VerifierRemarks = remarks

	documentJSON, err := json.Marshal(document)
	if err != nil {
		return err
	}

	return ctx.GetStub().PutState(receiptNumber, documentJSON)
}

// RejectDocument allows a verifier to reject a document
func (c *LandRecordContract) RejectDocument(ctx contractapi.TransactionContextInterface,
	receiptNumber string, verifierID string, remarks string) error {

	document, err := c.GetDocument(ctx, receiptNumber)
	if err != nil {
		return err
	}

	if document.Status != "submitted" {
		return fmt.Errorf("document is already %s, cannot reject", document.Status)
	}

	// Update document status
	document.Status = "rejected"
	document.VerifiedAt = time.Now().Format(time.RFC3339)
	document.VerifiedBy = verifierID
	document.VerifierRemarks = remarks

	documentJSON, err := json.Marshal(document)
	if err != nil {
		return err
	}

	return ctx.GetStub().PutState(receiptNumber, documentJSON)
}

// GetDocument retrieves a document by receipt number
func (c *LandRecordContract) GetDocument(ctx contractapi.TransactionContextInterface,
	receiptNumber string) (*LandDocument, error) {

	documentJSON, err := ctx.GetStub().GetState(receiptNumber)
	if err != nil {
		return nil, fmt.Errorf("failed to read document: %v", err)
	}
	if documentJSON == nil {
		return nil, fmt.Errorf("document %s does not exist", receiptNumber)
	}

	var document LandDocument
	err = json.Unmarshal(documentJSON, &document)
	if err != nil {
		return nil, err
	}

	return &document, nil
}

// DocumentExists checks if a document exists
func (c *LandRecordContract) DocumentExists(ctx contractapi.TransactionContextInterface,
	receiptNumber string) (bool, error) {

	documentJSON, err := ctx.GetStub().GetState(receiptNumber)
	if err != nil {
		return false, fmt.Errorf("failed to read document: %v", err)
	}

	return documentJSON != nil, nil
}

// GetAllDocuments returns all documents
func (c *LandRecordContract) GetAllDocuments(ctx contractapi.TransactionContextInterface) ([]*LandDocument, error) {
	resultsIterator, err := ctx.GetStub().GetStateByRange("", "")
	if err != nil {
		return nil, err
	}
	defer resultsIterator.Close()

	var documents []*LandDocument
	for resultsIterator.HasNext() {
		queryResponse, err := resultsIterator.Next()
		if err != nil {
			return nil, err
		}

		var document LandDocument
		err = json.Unmarshal(queryResponse.Value, &document)
		if err != nil {
			// Skip documents that can't be unmarshaled (might be from different chaincode or invalid)
			continue
		}
		
		// Only include documents with docType "landDocument"
		if document.DocType == "landDocument" {
			// Ensure approvalSteps is initialized (for backward compatibility)
			if document.ApprovalSteps == nil {
				document.ApprovalSteps = []ApprovalStep{}
			}
			documents = append(documents, &document)
		}
	}

	return documents, nil
}

// GetDocumentsByStatus returns documents with a specific status
func (c *LandRecordContract) GetDocumentsByStatus(ctx contractapi.TransactionContextInterface,
	status string) ([]*LandDocument, error) {

	queryString := fmt.Sprintf(`{"selector":{"docType":"landDocument","status":"%s"}}`, status)
	return c.queryDocuments(ctx, queryString)
}

// GetDocumentsByVerifier returns documents verified by a specific verifier
func (c *LandRecordContract) GetDocumentsByVerifier(ctx contractapi.TransactionContextInterface,
	verifierID string) ([]*LandDocument, error) {

	queryString := fmt.Sprintf(`{"selector":{"docType":"landDocument","verifiedBy":"%s"}}`, verifierID)
	return c.queryDocuments(ctx, queryString)
}

// queryDocuments is a helper function for querying documents
func (c *LandRecordContract) queryDocuments(ctx contractapi.TransactionContextInterface,
	queryString string) ([]*LandDocument, error) {

	resultsIterator, err := ctx.GetStub().GetQueryResult(queryString)
	if err != nil {
		return nil, err
	}
	defer resultsIterator.Close()

	var documents []*LandDocument
	for resultsIterator.HasNext() {
		queryResponse, err := resultsIterator.Next()
		if err != nil {
			return nil, err
		}

		var document LandDocument
		err = json.Unmarshal(queryResponse.Value, &document)
		if err != nil {
			return nil, err
		}
		documents = append(documents, &document)
	}

	return documents, nil
}

// ForwardDocument records an officer's approval/forward action
func (c *LandRecordContract) ForwardDocument(ctx contractapi.TransactionContextInterface,
	receiptNumber string, officerID string, officerRole string, 
	action string, remarks string, forwardedTo string) error {

	document, err := c.GetDocument(ctx, receiptNumber)
	if err != nil {
		return err
	}

	if document.Status == "rejected" {
		return fmt.Errorf("cannot forward a rejected document")
	}

	if document.Status == "verified" && action == "forwarded" {
		return fmt.Errorf("document already verified, cannot forward again")
	}

	// Create approval step
	currentTime := time.Now().Format(time.RFC3339)
	approvalStep := ApprovalStep{
		OfficerID:   officerID,
		OfficerRole: officerRole,
		Action:      action,
		Remarks:     remarks,
		Timestamp:   currentTime,
		ForwardedTo: forwardedTo,
	}

	// Add to approval steps array
	document.ApprovalSteps = append(document.ApprovalSteps, approvalStep)

	// Update verification fields with current officer's details on each acceptance
	if action == "forwarded" || action == "accepted" {
		document.VerifiedAt = currentTime
		document.VerifiedBy = officerID
		document.VerifierRemarks = fmt.Sprintf("[%s] %s", officerRole, remarks)
	}

	// Update status based on action
	if action == "rejected" {
		document.Status = "rejected"
	}

	documentJSON, err := json.Marshal(document)
	if err != nil {
		return err
	}

	return ctx.GetStub().PutState(receiptNumber, documentJSON)
}

// UpdatePattaID updates the Patta certificate ID for a verified document
func (c *LandRecordContract) UpdatePattaID(ctx contractapi.TransactionContextInterface,
	receiptNumber string, pattaID string) error {

	document, err := c.GetDocument(ctx, receiptNumber)
	if err != nil {
		return err
	}

	// Check if document has final approval (last approval step has action="accepted")
	hasFinalApproval := false
	if len(document.ApprovalSteps) > 0 {
		lastApproval := document.ApprovalSteps[len(document.ApprovalSteps)-1]
		if lastApproval.Action == "accepted" {
			hasFinalApproval = true
		}
	}

	// Allow Patta issuance if status is "verified" OR if document has final approval
	if document.Status != "verified" && !hasFinalApproval {
		return fmt.Errorf("cannot issue Patta for document with status: %s and no final approval", document.Status)
	}

	if document.PattaID != "" {
		return fmt.Errorf("Patta already issued for this document: %s", document.PattaID)
	}

	// Update Patta information
	document.PattaID = pattaID
	document.PattaIssuedAt = time.Now().Format(time.RFC3339)

	documentJSON, err := json.Marshal(document)
	if err != nil {
		return err
	}

	return ctx.GetStub().PutState(receiptNumber, documentJSON)
}

// GetDocumentHistory returns the history of a document
func (c *LandRecordContract) GetDocumentHistory(ctx contractapi.TransactionContextInterface,
	receiptNumber string) ([]HistoryRecord, error) {

	resultsIterator, err := ctx.GetStub().GetHistoryForKey(receiptNumber)
	if err != nil {
		return nil, err
	}
	defer resultsIterator.Close()

	var records []HistoryRecord
	for resultsIterator.HasNext() {
		response, err := resultsIterator.Next()
		if err != nil {
			return nil, err
		}

		var document LandDocument
		if len(response.Value) > 0 {
			err = json.Unmarshal(response.Value, &document)
			if err != nil {
				return nil, err
			}

			record := HistoryRecord{
				TxID:      response.TxId,
				Timestamp: time.Unix(response.Timestamp.Seconds, int64(response.Timestamp.Nanos)).String(),
				Document:  document,
			}
			records = append(records, record)
		}
	}

	return records, nil
}

func main() {
	chaincode, err := contractapi.NewChaincode(&LandRecordContract{})
	if err != nil {
		fmt.Printf("Error creating land record chaincode: %v\n", err)
		return
	}

	if err := chaincode.Start(); err != nil {
		fmt.Printf("Error starting land record chaincode: %v\n", err)
	}
}
