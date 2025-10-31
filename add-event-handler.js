import { addEvent } from './events.js';

document.addEventListener('DOMContentLoaded', () => {
  const form = document.querySelector('.event-form');

  if (!form) {
    console.error('Event form not found');
    return;
  }

  form.addEventListener('submit', async (e) => {
    e.preventDefault();

    const submitButton = form.querySelector('button[type="submit"]');
    const originalText = submitButton.textContent;

    const eventName = document.getElementById('event_name').value.trim();
    const eventDate = document.getElementById('event_date').value;
    const status = document.getElementById('status').value;

    if (!eventName || !eventDate || !status) {
      alert('Please fill in all fields');
      return;
    }

    submitButton.disabled = true;
    submitButton.textContent = 'Adding...';

    const result = await addEvent(eventName, eventDate, status);

    if (result.success) {
      alert('Event added successfully!');
      window.location.href = 'index.html';
    } else {
      alert('Error adding event: ' + result.error);
      submitButton.disabled = false;
      submitButton.textContent = originalText;
    }
  });
});
