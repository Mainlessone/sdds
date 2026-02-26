import { test, expect } from '@playwright/test';

test.describe('Job Searcher Tool', () => {
  test.beforeEach(async ({ page }) => {
    // Assuming the application is served at the root
    await page.goto('/');
  });

  test('Page Title and Header', async ({ page }) => {
    await expect(page).toHaveTitle(/Job Searcher/i);
    const header = page.locator('header h1');
    await expect(header).toContainText('Job Searcher');
  });

  test('Initial Job Grid Load', async ({ page }) => {
    // Plan specifies at least 6-8 mock job listings
    const jobCards = page.locator('.job-card');
    const count = await jobCards.count();
    expect(count).toBeGreaterThanOrEqual(6);
    
    // Verify structure of a job card
    const firstCard = jobCards.first();
    await expect(firstCard.locator('.job-title')).toBeVisible();
    await expect(firstCard.locator('.job-company')).toBeVisible();
    await expect(firstCard.locator('.job-location')).toBeVisible();
    await expect(firstCard.locator('.job-type')).toBeVisible();
  });

  test('Search by Keyword', async ({ page }) => {
    const searchInput = page.locator('#search-keyword');
    const jobCards = page.locator('.job-card');
    
    // Find a specific job title from the data and search for it
    const firstJobTitle = await jobCards.first().locator('.job-title').textContent();
    await searchInput.fill(firstJobTitle || '');
    
    // Verify results
    const filteredCount = await jobCards.count();
    expect(filteredCount).toBeGreaterThan(0);
    for (let i = 0; i < filteredCount; i++) {
      const title = await jobCards.nth(i).locator('.job-title').textContent();
      expect(title?.toLowerCase()).toContain(firstJobTitle?.toLowerCase());
    }
  });

  test('Filter by Location', async ({ page }) => {
    const locationInput = page.locator('#search-location');
    const jobCards = page.locator('.job-card');
    
    await locationInput.fill('Remote');
    
    const filteredCount = await jobCards.count();
    // Assuming some jobs are remote based on the plan
    for (let i = 0; i < filteredCount; i++) {
      const location = await jobCards.nth(i).locator('.job-location').textContent();
      expect(location?.toLowerCase()).toContain('remote');
    }
  });

  test('Combined Search and Location Filter', async ({ page }) => {
    const searchInput = page.locator('#search-keyword');
    const locationInput = page.locator('#search-location');
    
    await searchInput.fill('Engineer');
    await locationInput.fill('New York');
    
    const jobCards = page.locator('.job-card');
    const count = await jobCards.count();
    
    for (let i = 0; i < count; i++) {
      const cardText = await jobCards.nth(i).innerText();
      expect(cardText.toLowerCase()).toContain('engineer');
      expect(cardText.toLowerCase()).toContain('new york');
    }
  });

  test('Job Detail View', async ({ page }) => {
    const firstJobCard = page.locator('.job-card').first();
    const jobTitle = await firstJobCard.locator('.job-title').textContent();
    
    // Click card to open details
    await firstJobCard.click();
    
    // Verify modal or expanded view
    const detailView = page.locator('#job-detail-modal, .job-details-expanded');
    await expect(detailView).toBeVisible();
    await expect(detailView.locator('.detail-title')).toContainText(jobTitle || '');
    await expect(detailView.locator('.detail-description')).not.toBeEmpty();
    
    // Close detail view
    const closeButton = detailView.locator('.close-button');
    await closeButton.click();
    await expect(detailView).not.toBeVisible();
  });

  test('Empty State Message', async ({ page }) => {
    const searchInput = page.locator('#search-keyword');
    await searchInput.fill('ZxyQwert123NonExistent');
    
    const emptyState = page.locator('#empty-state');
    await expect(emptyState).toBeVisible();
    await expect(emptyState).toContainText(/no jobs match/i);
    
    const jobCards = page.locator('.job-card');
    await expect(jobCards).toHaveCount(0);
  });

  test('Mobile Responsiveness', async ({ page }) => {
    await page.setViewportSize({ width: 375, height: 667 });
    
    const searchSection = page.locator('.search-section');
    await expect(searchSection).toBeVisible();
    
    const jobGrid = page.locator('#job-grid');
    // In mobile, grid usually becomes 1 column
    await expect(jobGrid).toHaveCSS('display', /grid|flex/);
    
    const firstCard = page.locator('.job-card').first();
    await expect(firstCard).toBeVisible();
    const width = await firstCard.evaluate(el => el.clientWidth);
    expect(width).toBeLessThan(375);
  });
});
