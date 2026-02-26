I will check if `cli_help` has information about the `/speckit.tasks` command and examine the `.speckit/plan.md` file to understand the project's requirements.
I will read the `.speckit/tasks.md` file to see if it already contains the task checklist or needs to be populated based on the plan.
I will check for the existence of a `.gemini/commands` directory and read the `.speckit/tasks.md` file again to ensure I haven't missed any existing content.
I will read the `sdds.sh` script to see if it contains any logic or definitions for the `/speckit.tasks` command.
Based on the detailed technical plan for the Job Searcher tool, here is the breakdown of actionable tasks:

### Phase 1: Cleanup & Setup
- [x] Delete legacy `apps.html` file from the root directory.
- [x] Create `index.html` with basic HTML5 scaffolding (header, main, footer).
- [x] Set up the container for the search interface and job results grid.

### Phase 2: UI Implementation (Vanilla CSS)
- [x] Implement global styles and professional color palette (Background `#f4f7f6`, Primary `#2563eb`).
- [x] Design and style the Search Bar and Location Filter inputs.
- [x] Create the responsive Job Grid layout using CSS Grid/Flexbox.
- [x] Style job cards with hover effects, typography, and status tags (Remote/Full-time).
- [x] Add responsive breakpoints for mobile and tablet views.

### Phase 3: Logic Implementation (Vanilla JavaScript)
- [x] Define the `JOBS_DATA` array with 6-8 mock job listings (ID, Title, Company, Location, Description, etc.).
- [x] Create a rendering function to dynamically inject job cards into the DOM.
- [x] Implement keyword search logic to filter jobs by title and description.
- [x] Implement location filtering logic.
- [x] Add event listeners to search inputs for real-time filtering and re-rendering.
- [x] Implement job detail view (modal or expansion) and empty state message.

### Phase 4: Verification
- [x] Manually verify search functionality and responsive layout across different screen sizes.
- [x] Ensure `index.html` is the primary entry point and all legacy links are removed.
