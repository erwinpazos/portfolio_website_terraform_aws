# Contributing to Portfolio Website

Thank you for your interest in contributing to this portfolio website template!

## Getting Started

1. Fork the repository
2. Clone your fork: `git clone https://github.com/yourusername/portfolio-website.git`
3. Install dependencies: `npm install`
4. Create a feature branch: `git checkout -b feature/your-feature-name`

## Development Setup

### Prerequisites
- Node.js 18+
- AWS CLI configured
- Terraform installed

### Local Development
```bash
# Start development server
npm run dev

# Build for production
npm run build

# Preview production build
npm run preview
```

### Infrastructure Development
```bash
# Navigate to terraform directory
cd terraform

# Initialize Terraform
terraform init

# Plan changes
terraform plan

# Apply changes (be careful!)
terraform apply
```

## Making Changes

1. Make your changes in a feature branch
2. Test your changes locally
3. Ensure all tests pass: `npm test`
4. Build successfully: `npm run build`
5. Update documentation if needed

## Submitting Changes

1. Commit your changes with a clear message
2. Push to your fork
3. Create a Pull Request with:
   - Clear description of changes
   - Screenshots if UI changes
   - Testing instructions

## Code Style

- Use TypeScript for all new code
- Follow existing code formatting
- Use meaningful variable and function names
- Add comments for complex logic

## Infrastructure Changes

- Test infrastructure changes in a separate AWS account first
- Document any new AWS resources or permissions needed
- Update cost estimates in README if applicable

## Questions?

Feel free to open an issue for any questions or suggestions!