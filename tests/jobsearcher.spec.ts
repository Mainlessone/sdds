import { test, expect } from '@playwright/test';
import path from 'path';

test.describe('Job Searcher Application', () => {
  test.beforeEach(async ({ page }) => {
    // Navigate to the index.html file in the root directory
    const filePath = path.resolve(process.cwd(), 'index.html');
    await page.goto(`file://${filePath}`);
  });

  test('should have the correct page title and header', async ({ page }) => {
    await expect(page).toHaveTitle('Job Searcher');
    const h1 = page.locator('header h1');
    await expect(h1).toBeVisible();
    await expect(h1).toHaveText('JobSearcher');
  });

  test('should display initial set of jobs', async ({ page }) => {
    const jobCards = page.locator('.job-card');
    const count = await jobCards.count();
    expect(count).toBeGreaterThan(5); // We added 8 jobs
  });

  test('should filter jobs by keyword', async ({ page }) => {
    const keywordInput = page.locator('#keyword-search');
    await keywordInput.fill('Frontend');
    
    const jobCards = page.locator('.job-card');
    const count = await jobCards.count();
    
    // Check if filtered cards contain the keyword
    for (let i = 0; i < count; i++) {
        const text = await jobCards.nth(i).innerText();
        expect(text.toLowerCase()).toContain('frontend');
    }
  });

  test('should filter jobs by location', async ({ page }) => {
    const locationInput = page.locator('#location-search');
    await locationInput.fill('Remote');
    
    const jobCards = page.locator('.job-card');
    const count = await jobCards.count();
    
    // Check if filtered cards contain the location
    for (let i = 0; i < count; i++) {
        const text = await jobCards.nth(i).innerText();
        expect(text.toLowerCase()).toContain('remote');
    }
  });

  test('should show empty state when no jobs match', async ({ page }) => {
    const keywordInput = page.locator('#keyword-search');
    await keywordInput.fill('NonExistentJobTitleXYZ');
    
    const jobCards = page.locator('.job-card');
    await expect(jobCards).toHaveCount(0);
    
    const emptyState = page.locator('#empty-state');
    await expect(emptyState).toBeVisible();
    await expect(emptyState).toHaveText(/No jobs found/);
  });

  test('should open job detail modal when a card is clicked', async ({ page }) => {
    const firstJobCard = page.locator('.job-card').first();
    const jobTitle = await firstJobCard.locator('h2').innerText();
    
    await firstJobCard.click();
    
    const modal = page.locator('#job-modal');
    await expect(modal).toBeVisible();
    
    const modalTitle = page.locator('#modal-body h2');
    await expect(modalTitle).toHaveText(jobTitle);
  });

  test('should close modal when close button is clicked', async ({ page }) => {
    await page.locator('.job-card').first().click();
    const modal = page.locator('#job-modal');
    await expect(modal).toBeVisible();
    
    await page.locator('#close-modal').click();
    await expect(modal).not.toBeVisible();
  });

  test('should have responsive design (mobile)', async ({ page }) => {
    await page.setViewportSize({ width: 375, height: 667 });
    
    const searchContainer = page.locator('.search-container');
    await expect(searchContainer).toHaveCSS('flex-direction', 'column');
    
    const jobGrid = page.locator('#job-grid');
    // In mobile view, it should be a single column. 
    // Computed value might be a single pixel value like "343px" instead of "1fr".
    const gridColumns = await jobGrid.evaluate(el => getComputedStyle(el).gridTemplateColumns);
    const columnCount = gridColumns.split(' ').length;
    expect(columnCount).toBe(1);
  });
});
