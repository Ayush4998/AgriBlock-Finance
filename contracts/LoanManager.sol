// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

contract LoanManager {
    struct Loan {
        uint256 id;
        address farmer;
        uint256 amount;
        string purpose;
        string documentHash; // IPFS hash for loan document
        bool approved;
        bool disbursed;
        uint256 repaidAmount;
    }
    address public admin;
    uint256 public nextLoanId;
    mapping(uint256 => Loan) public loans;
    function getLoanCount() public view returns (uint256) {
        return nextLoanId;
    }
    

    event LoanApplied(uint256 loanId, address farmer);
    event LoanApproved(uint256 loanId);
    event LoanDisbursed(uint256 loanId);
    event LoanRepaid(uint256 loanId, uint256 amount);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can perform this");
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    function applyForLoan(
        uint256 amount,
        string calldata purpose,
        string calldata documentHash
    ) external {
        loans[nextLoanId] = Loan(
            nextLoanId,
            msg.sender,
            amount,
            purpose,
            documentHash,
            false,
            false,
            0
        );
        emit LoanApplied(nextLoanId, msg.sender);
        nextLoanId++;
    }

    function approveLoan(uint256 loanId) external onlyAdmin {
        require(!loans[loanId].approved, "Loan already approved");
        loans[loanId].approved = true;
        emit LoanApproved(loanId);
    }

    function disburseLoan(uint256 loanId) external onlyAdmin {
        require(loans[loanId].approved, "Loan not approved");
        require(!loans[loanId].disbursed, "Already disbursed");
        loans[loanId].disbursed = true;
        emit LoanDisbursed(loanId);
    }

    function recordRepayment(uint256 loanId, uint256 amount) external {
        require(msg.sender == loans[loanId].farmer, "Only borrower can repay");
        loans[loanId].repaidAmount += amount;
        emit LoanRepaid(loanId, amount);
    }
}
