I will search for any documentation or implementation of "Speckit" in the codebase to understand how to execute the requested commands.
I will search for any `GEMINI.md` files in the repository that might contain the "Speckit" command definitions or other foundational mandates.
I will use the `cli_help` tool to ask about the "Speckit" commands and see if they are a built-in feature of the Gemini CLI.
I will check the contents of the `.speckit` directory and look for any other files in the project that might define the "Speckit" workflow or commands.
I will read the `plan.md` and `tasks.md` files in the `.speckit` directory to understand the existing structure and content, which might provide insights into the "Speckit" workflow.
I will read the `sdds.sh` script to understand how it orchestrates the development process and if it provides any more information about the "Speckit" commands.
I will examine the `Formula/sdds.rb` file and check for any configuration files that might be hidden by `.geminiignore` or `.gitignore` to see if they contain definitions for the "Speckit" commands.
I will check the `package.json` file to see if there are any dependencies or scripts that might be related to "Speckit" or the "Spec-Driven Development System".
I will read the `apps.html` file to understand its content and determine what needs to be removed or replaced when creating the job searcher tool.
# Technical Plan - Job Searcher Tool

This plan outlines the removal of the legacy `apps.html` and the implementation of a modern, functional Job Searcher tool.

## 1. Project Constitution
*   **Architectural Pattern:** Single-page application (SPA) architecture using Vanilla HTML, CSS, and JavaScript.
*   **Design Philosophy:** Minimalist, high-contrast, and professional interface focusing on usability and speed.
*   **Standards:**
    *   Responsive design using CSS Flexbox and Grid.
    *   Semantic HTML5 elements for accessibility.
    *   Modular JavaScript with clear separation of data (mock jobs) and UI logic.
    *   No external dependencies for core functionality (Vanilla stack).

## 2. Specification
*   **Removal:** Delete `apps.html` and any associated legacy assets.
*   **New Entry Point:** `index.html` will serve as the primary tool interface.
*   **Functional Requirements:**
    *   **Search Bar:** Users can filter jobs by keyword (title, company, or description).
    *   **Location Filter:** A separate input to filter jobs by location.
    *   **Job Grid:** A responsive grid displaying job cards with Title, Company, Location, and Type (e.g., Remote, Full-time).
    *   **Detail View:** Clicking a card displays an expanded view of the job description and requirements.
    *   **Empty State:** Informative message when no jobs match the search criteria.
*   **Data Model:**
    *   Job Object: `id`, `title`, `company`, `location`, `type`, `salary`, `description`, `postedDate`.

## 3. Implementation Plan

### Phase 1: Cleanup & Setup
1.  **Delete `apps.html`**: Remove the existing file from the root directory.
2.  **Create `index.html`**: Scaffolding the basic HTML structure including `<header>`, `<main>` (search and results), and `<footer>`.

### Phase 2: UI Implementation (Vanilla CSS)
1.  **Layout**: Implement a centered layout with a hero section for the search bar and a grid for job results.
2.  **Styling**:
    *   Use a professional color palette: Background `#f4f7f6`, Primary `#2563eb`, Text `#1f2937`.
    *   Job cards with hover effects, subtle borders, and clear typography.
    *   Responsive breakpoints for mobile, tablet, and desktop views.

### Phase 3: Logic Implementation (Vanilla JavaScript)
1.  **Data Layer**: Define a constant `JOBS_DATA` array with at least 6-8 mock job listings.
2.  **Rendering Engine**: Functions to create and inject job card components into the DOM.
3.  **Search Logic**: Event listeners for search inputs to filter the `JOBS_DATA` and trigger re-renders.
4.  **Interactivity**: Implement a simple modal or expansion logic for job details.

### Phase 4: Verification
1.  **Manual Test**: Verify search responsiveness and layout integrity across screen sizes.
2.  **Automated Test**: Prepare for Playwright test generation as part of the SDDS workflow to verify search functionality and file presence.
