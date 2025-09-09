// SPDX-License-Identifier: MIT
// This is a standard license identifier, good practice for all contracts.
pragma solidity ^0.8.20;

/**
 * @title CharityChain
 * @dev This is the final version of the smart contract for your project.
 * It is the "Magical Notice Board" that lives on the Polygon blockchain
 * and keeps a permanent, transparent record of all financial activities.
 */
contract CharityChain {

    // --- State Variables (The Board's Memory) ---

    // 'owner' is the address of the person who deploys the contract (you).
    // Only the owner has permission to perform administrative tasks.
    address public owner;

    // 'oracleAddress' is the address of our "Trusted Announcer" server.
    // Only this address can report new bank/UPI donations.
    address public oracleAddress;

    // A simple counter to give each new campaign a unique ID number.
    uint256 public campaignCounter;

    // --- Data Structures (The Template for Information) ---
    
    // This 'struct' defines the template for a fundraising campaign.
    // Every campaign will have these pieces of information.
    struct Campaign {
        uint256 id;
        string name;
        string description;
        uint256 goal;          // The fundraising target, stored in Wei for precision.
        uint256 amountRaised;  // The current balance of the campaign, stored in Wei.
        bool isActive;
    }
    
    // A 'mapping' is like a digital filing cabinet. This one stores every campaign,
    // organized by its unique ID number for quick lookups.
    mapping(uint256 => Campaign) public campaigns;

    // --- Events (Public Announcements) ---
    
    // Events are crucial. They act as signals that our website can listen for
    // to know when the data on the board has changed.
    event CampaignCreated(uint256 indexed id, string name, uint256 goal);
    event FiatDonationRecorded(uint256 indexed campaignId, uint256 amount, string paymentGatewayTxId);
    event ExpenditureRecorded(uint256 indexed campaignId, uint256 amount, string description);


    // --- Modifiers (The Rules of the Board) ---

    // A 'modifier' is a reusable rule check for our functions.
    modifier onlyOwner() {
        require(msg.sender == owner, "Error: Only the owner can perform this action.");
        _; // This means "continue with the function if the check passes."
    }

    modifier onlyOracle() {
        require(msg.sender == oracleAddress, "Error: Only the trusted oracle can perform this action.");
        _;
    }


    // --- Constructor (The Initial Setup) ---
    
    // The constructor runs only once, at the exact moment you deploy the contract.
    // It sets you (the deployer) as the owner.
    constructor() {
        owner = msg.sender;
        oracleAddress = msg.sender; // We set the oracle to you initially. You must change it to your server's address later.
    }


    // --- Administrative Functions ---

    /**
     * @dev Allows the owner to update the address of the "Trusted Announcer" (Oracle).
     * This is a critical step to authorize your Node.js server.
     */
    function setOracleAddress(address _newOracleAddress) public onlyOwner {
        oracleAddress = _newOracleAddress;
    }

    // --- Core Functions ---

    /**
     * @dev Allows the owner to create a new fundraising campaign.
     * Takes the goal in whole MATIC to be user-friendly.
     */
    function createCampaign(string memory _name, string memory _description, uint256 _goalInMatic) public onlyOwner {
        campaignCounter++;
        // We convert the goal from whole MATIC to Wei (1 MATIC = 10^18 Wei) for on-chain math.
        uint256 goalInWei = _goalInMatic * 1 ether; 
        
        campaigns[campaignCounter] = Campaign({
            id: campaignCounter,
            name: _name,
            description: _description,
            goal: goalInWei,
            amountRaised: 0,
            isActive: true
        });
        emit CampaignCreated(campaignCounter, _name, goalInWei);
    }

    /**
     * @dev The Oracle calls this function to record a verified bank/UPI donation.
     */
    function recordFiatDonation(uint256 _campaignId, uint256 _amountInWei, string memory _paymentGatewayTxId) public onlyOracle {
        Campaign storage campaign = campaigns[_campaignId];
        require(campaign.isActive, "This campaign is not active");

        campaign.amountRaised += _amountInWei;
        emit FiatDonationRecorded(_campaignId, _amountInWei, _paymentGatewayTxId);
    }

    /**
     * @dev The owner calls this to publicly record an expenditure from a campaign.
     */
    function recordExpenditure(uint256 _campaignId, uint256 _amountInWei, string memory _description) public onlyOwner {
        Campaign storage campaign = campaigns[_campaignId];
        require(campaign.isActive, "This campaign is not active");
        require(campaign.amountRaised >= _amountInWei, "Error: Expenditure exceeds available funds");

        campaign.amountRaised -= _amountInWei; // Subtract the expense from the total.
        emit ExpenditureRecorded(_campaignId, _amountInWei, _description);
    }

    // --- Read-Only Functions (For the Frontend) ---

    /**
     * @dev A free function for anyone to get the details of a single campaign.
     */
    function getCampaignDetails(uint256 _campaignId) public view returns (Campaign memory) {
        require(_campaignId > 0 && _campaignId <= campaignCounter, "This campaign does not exist");
        return campaigns[_campaignId];
    }

    /**
     * @dev A free function that returns a list of all campaigns.
     * This is very useful for your website's main dashboard.
     */
    function getCampaigns() public view returns (Campaign[] memory) {
        Campaign[] memory allCampaigns = new Campaign[](campaignCounter);

        for (uint256 i = 0; i < campaignCounter; i++) {
            // Campaign IDs start from 1, but array indices start from 0.
            allCampaigns[i] = campaigns[i + 1];
        }
        return allCampaigns;
    }
}

