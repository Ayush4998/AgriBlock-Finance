const hre = require("hardhat");

async function main() {
  const loanManagerAddress = "0xA51c1fc2f0D1a1b8494Ed1FE312d7C3a78Ed91C0";

  const loanManager = await hre.ethers.getContractAt("LoanManager", loanManagerAddress);

  const tx = await loanManager.applyForLoan(
    1000,
    "Buy farming equipment",
    "QmExampleIPFSHash123"
  );
  await tx.wait();
  console.log("Loan applied for successfully!");

  // Get the loan ID of the just applied loan
  const loanCount = await loanManager.getLoanCount();
  const appliedLoanId = Number(loanCount) - 1;

  try {
    const loan = await loanManager.loans(appliedLoanId);
    console.log("Applied Loan details:");
    console.log(`ID: ${loan.id}`);
    console.log(`Farmer: ${loan.farmer}`);
    console.log(`Amount: ${loan.amount}`);
    console.log(`Purpose: ${loan.purpose}`);
    console.log(`Document Hash: ${loan.documentHash}`);
    console.log(`Approved: ${loan.approved}`);
    console.log(`Disbursed: ${loan.disbursed}`);
    console.log(`Repaid Amount: ${loan.repaidAmount}`);
  } catch (err) {
    console.error("Could not fetch loan details. Make sure the loan exists and the contract address is correct.");
  }
}

main()
  .then(() => process.exit(0))
  .catch(err => {
    console.error(err);
    process.exit(1);
  });