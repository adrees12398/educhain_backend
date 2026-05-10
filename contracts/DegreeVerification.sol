// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract DegreeVerification {

    // ─── Structs ───────────────────────────────────────────────────────────────

    struct Degree {
        string  studentName;
        string  fatherName;
        string  degreeType;
        string  major;
        string  registrationNumber;
        string  cgpa;
        string  issueDate;
        string  graduationYear;
        bool    isValid;
        uint256 timestamp;
        address issuedBy;
        string  ipfsHash;
    }

    struct Log {
        address verifier;
        uint256 timestamp;
    }

    // ─── State ─────────────────────────────────────────────────────────────────

    mapping(string => Degree)       private degrees;
    mapping(address => string[])    private universityDegrees;
    mapping(address => string[])    private studentDegrees;
    mapping(string => Log[])        private verificationLogs;

    uint256 private totalDegrees;
    uint256 private totalVerifications;

    // ─── Events ────────────────────────────────────────────────────────────────

    event DegreeIssued(string degreeId, string studentName, address issuedBy);
    event DegreeRevoked(string degreeId, string reason, address revokedBy);
    event DegreeUpdated(string degreeId, string field, address updatedBy);
    event VerificationLogged(string degreeId, address verifier);

    // ─── Modifiers ─────────────────────────────────────────────────────────────

    modifier degreeExists(string memory _degreeId) {
        require(degrees[_degreeId].timestamp != 0, "Degree does not exist");
        _;
    }

    modifier onlyIssuer(string memory _degreeId) {
        require(
            degrees[_degreeId].issuedBy == msg.sender,
            "Only the issuing university can perform this action"
        );
        _;
    }

    // ─── Write Functions ───────────────────────────────────────────────────────

    function issueDegree(
        string memory _degreeId,
        string memory _studentName,
        string memory _fatherName,
        string memory _degreeType,
        string memory _major,
        string memory _regNum,
        string memory _cgpa,
        string memory _issueDate,
        string memory _gradYear,
        string memory _ipfsHash
    ) external {
        require(degrees[_degreeId].timestamp == 0, "Degree ID already exists");
        require(bytes(_degreeId).length > 0,      "Degree ID cannot be empty");
        require(bytes(_studentName).length > 0,   "Student name cannot be empty");

        degrees[_degreeId] = Degree({
            studentName:        _studentName,
            fatherName:         _fatherName,
            degreeType:         _degreeType,
            major:              _major,
            registrationNumber: _regNum,
            cgpa:               _cgpa,
            issueDate:          _issueDate,
            graduationYear:     _gradYear,
            isValid:            true,
            timestamp:          block.timestamp,
            issuedBy:           msg.sender,
            ipfsHash:           _ipfsHash
        });

        universityDegrees[msg.sender].push(_degreeId);
        totalDegrees++;

        emit DegreeIssued(_degreeId, _studentName, msg.sender);
    }

    function revokeDegree(
        string memory _degreeId,
        string memory _reason
    ) external degreeExists(_degreeId) onlyIssuer(_degreeId) {
        require(degrees[_degreeId].isValid, "Degree already revoked");
        degrees[_degreeId].isValid = false;
        emit DegreeRevoked(_degreeId, _reason, msg.sender);
    }

    function updateDegree(
        string memory _degreeId,
        string memory _field,
        string memory _value
    ) external degreeExists(_degreeId) onlyIssuer(_degreeId) {
        // Only ipfsHash update supported on-chain (other fields are immutable by design)
        require(
            keccak256(bytes(_field)) == keccak256(bytes("ipfsHash")),
            "Only ipfsHash field can be updated on-chain"
        );
        degrees[_degreeId].ipfsHash = _value;
        emit DegreeUpdated(_degreeId, _field, msg.sender);
    }

    function logVerification(string memory _degreeId)
        external
        degreeExists(_degreeId)
    {
        verificationLogs[_degreeId].push(Log({
            verifier:  msg.sender,
            timestamp: block.timestamp
        }));
        totalVerifications++;
        emit VerificationLogged(_degreeId, msg.sender);
    }

    // ─── Read Functions ────────────────────────────────────────────────────────

    function getDegree(string memory _degreeId)
        external
        view
        degreeExists(_degreeId)
        returns (
            string  memory studentName,
            string  memory fatherName,
            string  memory degreeType,
            string  memory major,
            string  memory regNum,
            string  memory cgpa,
            string  memory issueDate,
            string  memory gradYear,
            bool           isValid,
            uint256        timestamp,
            address        issuedBy,
            string  memory ipfsHash
        )
    {                                                           
        Degree memory d = degrees[_degreeId];
        return (
            d.studentName,
            d.fatherName,
            d.degreeType,
            d.major,
            d.registrationNumber,
            d.cgpa,
            d.issueDate,
            d.graduationYear,
            d.isValid,
            d.timestamp,
            d.issuedBy,
            d.ipfsHash
        );
    }

    function getUniversityDegrees(address _university)
        external
        view
        returns (string[] memory)
    {
        return universityDegrees[_university];
    }

    function getStudentDegrees(address _student)
        external
        view
        returns (string[] memory)
    {
        return studentDegrees[_student];
    }

    function getVerificationLogs(string memory _degreeId)
        external
        view
        degreeExists(_degreeId)
        returns (Log[] memory)
    {
        return verificationLogs[_degreeId];
    }

    function getTotalDegrees() external view returns (uint256) {
        return totalDegrees;
    }

    function getTotalVerifications() external view returns (uint256) {
        return totalVerifications;
    }
}
