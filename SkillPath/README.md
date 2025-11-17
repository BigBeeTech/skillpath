# SkillPath

A decentralized learning management system built on the Stacks blockchain using Clarity smart contracts.

## Overview

SkillPath revolutionizes online education by creating a trustless platform where instructors can create courses, students can enroll and track progress, and certificates are issued on-chain for permanent verification. All transactions are peer-to-peer, eliminating intermediaries and ensuring instructors receive full payment.

## How It Works

### For Instructors
1. Create courses with title, description, pricing, and lesson structure
2. Receive payments directly when students enroll
3. Track student progress and completion rates
4. Issue verifiable blockchain certificates to successful students
5. Manage multiple courses from a single account

### For Students
1. Browse available courses and enroll with STX payment
2. Track your learning progress on-chain
3. Update progress as you complete lessons
4. Mark courses as completed when finished
5. Receive blockchain certificates as proof of achievement

### For Verifiers
1. Check certificate authenticity using blockchain records
2. Verify student credentials for employment or education
3. View complete learning history of any student
4. Confirm instructor credentials and course offerings

## Key Features

- **Decentralized Course Hosting**: No central authority controls course content
- **Direct Instructor Payments**: Students pay instructors directly with zero platform fees
- **Immutable Progress Records**: Learning history cannot be altered or deleted
- **Verifiable Certificates**: Certificates are permanently recorded on blockchain
- **Student Portfolio Management**: Track all enrollments and achievements in one place
- **Instructor Dashboard**: Manage multiple courses and student progress
- **Free Course Support**: Instructors can offer courses at zero cost

## Smart Contract Functions

### Public Functions

**create-course(title, description, price, total-lessons)**
- Create a new course with specified parameters
- Returns unique course ID for tracking
- Instructor is automatically set as course creator

**enroll-in-course(course-id)**
- Enroll in a course by ID
- Automatically transfers payment to instructor
- Records enrollment timestamp on-chain
- Prevents duplicate enrollments

**update-progress(course-id, lessons-completed)**
- Update learning progress for a specific course
- Tracks number of lessons completed
- Cannot exceed total lesson count
- Can only update your own progress

**complete-course(course-id)**
- Mark a course as completed
- Requires all lessons to be finished
- Sets completion status for certificate issuance
- Can only be done once per course

**issue-certificate(course-id, student)**
- Instructor-only function to issue certificates
- Verifies student completed all lessons
- Creates permanent on-chain certificate record
- Includes course title and instructor details

### Read-Only Functions

**get-course-details(course-id)**
- Returns complete course information
- Includes instructor, title, description, price, and lesson count

**get-enrollment-status(course-id, student)**
- Returns student's enrollment details for a course
- Shows enrollment date, progress, and completion status

**get-certificate(course-id, student)**
- Returns certificate details if issued
- Includes issue date, course title, and instructor

**get-instructor-courses(instructor)**
- Returns list of all courses created by an instructor
- Maximum 50 courses per instructor

**get-student-enrollments(student)**
- Returns list of all courses a student is enrolled in
- Maximum 100 enrollments per student

**get-total-certificates()**
- Returns total number of certificates issued platform-wide

## Use Cases

- Professional certification programs
- University and college courses
- Corporate training and development
- Skill-based bootcamps and workshops
- Continuing education credits
- Industry credential verification
- Self-paced online learning
- Micro-credential programs

## Technical Details

- **Language**: Clarity
- **Blockchain**: Stacks
- **Token**: STX
- **Contract Size**: ~200 lines
- **Max Courses per Instructor**: 50
- **Max Enrollments per Student**: 100

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing
- Basic understanding of Clarity smart contracts

### Installation
```bash
git clone https://github.com/owolabenjade/skillpath
cd skillpath
clarinet check
```

### Testing
```bash
clarinet test
```

### Deployment
```bash
clarinet deploy
```

## Security Considerations

- Only course instructors can issue certificates
- Students cannot enroll in the same course twice
- Progress cannot exceed total lesson count
- Completed courses cannot be marked incomplete
- Certificates are immutable once issued
- Payment transfers are atomic and secure

## Data Structures

### Course
- instructor: principal
- title: string (max 100 characters)
- description: string (max 500 characters)
- price: uint (in micro-STX)
- total-lessons: uint
- active: bool
- created-at: block height

### Enrollment
- enrolled-at: block height
- progress: uint (lessons completed)
- completed: bool
- certificate-issued: bool

### Certificate
- issued-at: block height
- course-title: string
- instructor: principal

## Future Enhancements

- Multi-instructor courses
- Student reviews and ratings
- Course prerequisites
- Time-limited access periods
- Subscription-based courses
- Partial refunds for incomplete courses
- NFT-based certificates
- Course recommendation system
- Peer-to-peer learning groups
- Gamification with achievement badges

## Error Codes

- `u100`: Owner-only operation
- `u101`: Course or enrollment not found
- `u102`: Already enrolled in course
- `u103`: Not enrolled in course
- `u104`: Invalid progress value
- `u105`: Course already exists
- `u106`: Insufficient payment
- `u107`: Course already completed
- `u108`: Unauthorized action

## License

MIT License

## Contributing

Contributions are welcome. Please open an issue or submit a pull request for improvements, bug fixes, or new features.

## Support

For questions or issues, please open a GitHub issue or contact the development team.