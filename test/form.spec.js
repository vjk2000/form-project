const { test, expect } = require('@playwright/test');

test.describe('Contact Form', () => {
  test('should load the form page', async ({ page }) => {
    await page.goto('/');
    await expect(page.locator('h1')).toContainText('Contact Form');
  });

  test('should submit form successfully', async ({ page }) => {
    await page.goto('/');
    
    // Fill out the form
    await page.getByTestId('name-input').fill('John Doe');
    await page.getByTestId('email-input').fill('john@example.com');
    await page.getByTestId('phone-input').fill('+1234567890');
    await page.getByTestId('message-input').fill('This is a test message');
    
    // Submit the form
    await page.getByTestId('submit-button').click();
    
    // Wait for success message
    await expect(page.getByTestId('success-message')).toBeVisible();
    await expect(page.getByTestId('success-message')).toContainText('Form submitted successfully!');
  });

  test('should show validation error for empty required fields', async ({ page }) => {
    await page.goto('/');
    
    // Try to submit empty form
    await page.getByTestId('submit-button').click();
    
    // Check HTML5 validation
    const nameInput = page.getByTestId('name-input');
    await expect(nameInput).toHaveAttribute('required');
    
    const emailInput = page.getByTestId('email-input');
    await expect(emailInput).toHaveAttribute('required');
  });

  test('should validate email format', async ({ page }) => {
    await page.goto('/');
    
    // Fill with invalid email
    await page.getByTestId('name-input').fill('John Doe');
    await page.getByTestId('email-input').fill('invalid-email');
    
    await page.getByTestId('submit-button').click();
    
    // Check HTML5 email validation
    const emailInput = page.getByTestId('email-input');
    await expect(emailInput).toHaveAttribute('type', 'email');
  });

  test('should clear form after successful submission', async ({ page }) => {
    await page.goto('/');
    
    // Fill and submit form
    await page.getByTestId('name-input').fill('Jane Doe');
    await page.getByTestId('email-input').fill('jane@example.com');
    await page.getByTestId('phone-input').fill('+9876543210');
    await page.getByTestId('message-input').fill('Another test message');
    
    await page.getByTestId('submit-button').click();
    
    // Wait for success message
    await expect(page.getByTestId('success-message')).toBeVisible();
    
    // Check that form is cleared
    await expect(page.getByTestId('name-input')).toHaveValue('');
    await expect(page.getByTestId('email-input')).toHaveValue('');
    await expect(page.getByTestId('phone-input')).toHaveValue('');
    await expect(page.getByTestId('message-input')).toHaveValue('');
  });

  test('should check API health endpoint', async ({ page }) => {
    const response = await page.request.get('/health');
    expect(response.status()).toBe(200);
    
    const data = await response.json();
    expect(data.status).toBe('healthy');
  });
});
