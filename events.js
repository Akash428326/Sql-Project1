import { supabase } from './supabase-client.js';

export async function loadEvents() {
  const eventsTableBody = document.getElementById('events-list');

  if (!eventsTableBody) {
    console.error('Events table body not found');
    return;
  }

  eventsTableBody.innerHTML = '<tr><td colspan="3" style="text-align: center;">Loading events...</td></tr>';

  try {
    const { data: events, error } = await supabase
      .from('events')
      .select('*')
      .order('event_date', { ascending: true });

    if (error) {
      throw error;
    }

    if (!events || events.length === 0) {
      eventsTableBody.innerHTML = '<tr><td colspan="3" style="text-align: center;">No events found. Add your first event!</td></tr>';
      return;
    }

    eventsTableBody.innerHTML = '';

    events.forEach(event => {
      const row = document.createElement('tr');

      const nameCell = document.createElement('td');
      nameCell.textContent = event.event_name;

      const dateCell = document.createElement('td');
      dateCell.textContent = new Date(event.event_date).toLocaleDateString('en-US', {
        year: 'numeric',
        month: 'short',
        day: 'numeric'
      });

      const statusCell = document.createElement('td');
      const statusBadge = document.createElement('span');
      statusBadge.className = `status-badge ${event.status.toLowerCase()}`;
      statusBadge.textContent = event.status;
      statusCell.appendChild(statusBadge);

      row.appendChild(nameCell);
      row.appendChild(dateCell);
      row.appendChild(statusCell);

      eventsTableBody.appendChild(row);
    });
  } catch (error) {
    console.error('Error loading events:', error);
    eventsTableBody.innerHTML = '<tr><td colspan="3" style="text-align: center; color: red;">Error loading events. Please refresh the page.</td></tr>';
  }
}

export async function addEvent(eventName, eventDate, status) {
  try {
    const { error } = await supabase.rpc('add_event', {
      p_name: eventName,
      p_date: eventDate,
      p_status: status
    });

    if (error) {
      throw error;
    }

    return { success: true };
  } catch (error) {
    console.error('Error adding event:', error);
    return { success: false, error: error.message };
  }
}
