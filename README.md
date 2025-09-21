# CourseSelect

A collaborative system for educational pathway development and academic offering selection built on the Stacks blockchain using Clarity smart contracts.

## Description

CourseSelect (also known as ProgramChoice) is a decentralized educational management platform that enables institutions to create courses, manage student enrollments, and define educational pathways. The system provides transparent and immutable record-keeping for academic achievements while allowing collaborative development of educational programs.

## Features

- **Course Management**: Create, update, and deactivate courses with instructor controls
- **Student Enrollment**: Secure enrollment and withdrawal system with capacity management
- **Educational Pathways**: Define and manage multi-course academic programs
- **Instructor Authorization**: Role-based access control for course instructors
- **Grade Recording**: Immutable academic record keeping with completion tracking
- **Capacity Management**: Automatic enrollment limits and waitlist prevention
- **Pathway Tracking**: Student progress monitoring across educational programs

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Node Version**: Compatible with latest Stacks node
- **Testing Framework**: Vitest with Clarinet SDK

### Smart Contract Architecture

The contract uses several key data structures:

- **Courses**: Store course metadata, instructor info, capacity, and enrollment counts
- **Enrollments**: Track student-course relationships with completion status
- **Pathways**: Define educational programs with required course sequences
- **Student Pathways**: Monitor individual progress through educational programs
- **Instructors**: Manage instructor approval and permissions

## Installation

### Prerequisites

- Node.js (v16 or higher)
- npm or yarn
- Clarinet CLI
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CourseSelect
```

2. Install dependencies:
```bash
cd CourseSelect_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Watch mode for development:
```bash
npm run test:watch
```

## Usage Examples

### Course Management

#### Creating a Course
```clarity
(contract-call? .CourseSelect create-course
  "Introduction to Computer Science"
  "Fundamental concepts of programming and computational thinking"
  u30
  u3)
```

#### Enrolling in a Course
```clarity
(contract-call? .CourseSelect enroll-in-course u1)
```

#### Completing a Course (Instructor only)
```clarity
(contract-call? .CourseSelect complete-course
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  u1
  "A")
```

### Pathway Management

#### Creating an Educational Pathway
```clarity
(contract-call? .CourseSelect create-pathway
  "Computer Science Degree"
  "Complete undergraduate program in computer science"
  (list u1 u2 u3 u4 u5))
```

#### Enrolling in a Pathway
```clarity
(contract-call? .CourseSelect enroll-in-pathway u1)
```

### Read-Only Functions

#### Get Course Information
```clarity
(contract-call? .CourseSelect get-course u1)
```

#### Check Enrollment Status
```clarity
(contract-call? .CourseSelect is-enrolled
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  u1)
```

## Contract Functions Documentation

### Public Functions

#### Course Management
- `create-course(title, description, capacity, credits)` - Create a new course
- `update-course(course-id, title, description, capacity, credits)` - Update course details (instructor only)
- `deactivate-course(course-id)` - Deactivate a course (instructor or owner only)

#### Enrollment Management
- `enroll-in-course(course-id)` - Enroll student in a course
- `withdraw-from-course(course-id)` - Withdraw from a course (before completion)
- `complete-course(student, course-id, grade)` - Mark course as completed with grade (instructor only)

#### Pathway Management
- `create-pathway(name, description, required-courses)` - Create educational pathway
- `enroll-in-pathway(pathway-id)` - Enroll student in pathway

#### Administrative
- `approve-instructor(instructor)` - Approve instructor permissions (owner only)

### Read-Only Functions

- `get-course(course-id)` - Retrieve course information
- `get-enrollment(student, course-id)` - Get enrollment details
- `get-pathway(pathway-id)` - Retrieve pathway information
- `get-student-pathway(student, pathway-id)` - Get student pathway progress
- `is-enrolled(student, course-id)` - Check enrollment status
- `get-instructor-status(instructor)` - Check instructor approval status
- `get-next-course-id()` - Get next available course ID
- `get-next-pathway-id()` - Get next available pathway ID

### Error Codes

- `u401` - Unauthorized access
- `u404` - Resource not found
- `u409` - Resource already exists
- `u400` - Invalid input parameters
- `u422` - Course capacity full
- `u403` - Not enrolled in course

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
::deploy_contract CourseSelect
```

3. Interact with functions using the console

### Testnet Deployment

1. Configure Stacks CLI with testnet:
```bash
stx make_keychain -t
```

2. Deploy to testnet:
```bash
clarinet deployments apply --devnet
```

### Mainnet Deployment

1. Configure production environment
2. Audit contract thoroughly
3. Deploy using Clarinet with mainnet configuration
4. Verify deployment on Stacks Explorer

## Security Notes

### Access Controls
- Contract owner has administrative privileges
- Instructors must be approved before creating courses
- Students can only withdraw from incomplete courses
- Only course instructors can mark completions and assign grades

### Data Integrity
- All academic records are immutable once recorded
- Enrollment counts are automatically managed
- Course capacity limits are strictly enforced
- Pathway requirements are validated on creation

### Best Practices
- Always validate input parameters
- Use read-only functions for data queries
- Test thoroughly before mainnet deployment
- Monitor contract interactions for unusual activity
- Keep private keys secure and use hardware wallets for mainnet

### Known Limitations
- Maximum 20 courses per pathway
- String lengths are limited (100 chars for titles, 500 for descriptions)
- Grade format is limited to 2 ASCII characters
- No built-in refund mechanism for course fees

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write comprehensive tests
4. Ensure all tests pass
5. Submit a pull request with detailed description

## License

ISC License - see LICENSE file for details

## Support

For technical support or questions about the CourseSelect contract, please open an issue in the repository or contact the development team.