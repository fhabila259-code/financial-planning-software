# Financial Planning Software

This project implements a comprehensive advisor platform for financial planning professionals. The smart contract enables advisors to manage client relationships, track investment portfolios, and monitor financial goal progress through blockchain-based data persistence.

## What This Does

The platform handles client onboarding with customizable risk profiles and demographic data. Financial advisors can set specific goals for retirement planning, wealth accumulation, or other objectives, then track progress over time. Portfolio allocation tracking covers major asset classes including stocks, bonds, real estate, and cash positions.

## Technical Notes

Built with role-based access controls where advisors manage their own client base. The contract uses structured data maps for efficient client lookups and maintains historical performance metrics. Investment returns support both positive and negative values using Clarity's int type for realistic portfolio modeling.

Designed with scalability in mind - the ID generation system allows unlimited client and goal creation while maintaining data integrity through proper authorization checks.
