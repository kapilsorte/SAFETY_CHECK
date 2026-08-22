let countdownValue = 3;
let timerInterval;

// SVG Circle properties for the countdown animation
const circle = document.getElementById('timerCircle');
const radius = circle.r.baseVal.value;
const circumference = radius * 2 * Math.PI;

document.addEventListener("DOMContentLoaded", () => {
    // Initialize SVG circle stroke at completely full (0 offset)
    circle.style.strokeDasharray = `${circumference} ${circumference}`;
    circle.style.strokeDashoffset = 0;
    
    // Start countdown and setup slider
    startCountdown();
    setupSwipeButton();
});

/**
 * Handles the 3-second countdown logic
 */
function startCountdown() {
    const numberDisplay = document.getElementById('countdownNumber');
    const warningText = document.getElementById('warningText');

    timerInterval = setInterval(() => {
        countdownValue--;
        
        // Update the visual math for the ring draining out
        const offset = ((3 - countdownValue) / 3) * circumference;
        circle.style.strokeDashoffset = offset;

        if (countdownValue > 0) {
            numberDisplay.textContent = countdownValue;
            warningText.textContent = `SOS will be triggered in ${countdownValue} seconds.`;
        } else {
            // When it reaches 0, stop the interval
            clearInterval(timerInterval);
            
            numberDisplay.textContent = "0";
            warningText.textContent = `SOS will be triggered in 0 seconds.`;
            
            // Wait 1000ms for the final circle animation to complete before redirecting
            setTimeout(() => {
                triggerSOS();
            }, 1000);
        }
    }, 1000);
}

/**
 * Executes when timer completely finishes
 */
function triggerSOS() {
    window.location.href = 'ActiveSOS.html'; // Change to match your target file
}

/**
 * Cancels the SOS and redirects to index.html
 */
function cancelSOS() {
    clearInterval(timerInterval); // Immediately halt the countdown
    window.location.href = '../index.html'; // Direct back to main screen
}

/**
 * Handles the drag/swipe logic for the Cancel button
 */
function setupSwipeButton() {
    const container = document.getElementById('swipeContainer');
    const thumb = document.getElementById('swipeThumb');
    const swipeText = document.getElementById('swipeText');
    
    let isDragging = false;
    let startX = 0;
    let currentX = 0;
    
    // Calculate maximum drag distance (container width - thumb width - padding)
    const maxDrag = container.clientWidth - thumb.clientWidth - 12; 

    // Helper: Start drag
    const startDrag = (e) => {
        isDragging = true;
        const clientX = e.type.includes('mouse') ? e.clientX : e.touches[0].clientX;
        startX = clientX - currentX;
        thumb.style.transition = 'none'; // Disable transition for instant finger tracking
    };

    // Helper: Dragging
    const onDrag = (e) => {
        if (!isDragging) return;
        
        const clientX = e.type.includes('mouse') ? e.clientX : e.touches[0].clientX;
        currentX = clientX - startX;

        // Constrain thumb within the container bounds
        if (currentX < 0) currentX = 0;
        if (currentX > maxDrag) currentX = maxDrag;

        thumb.style.transform = `translateX(${currentX}px)`;
        
        // Fade out text as thumb moves across
        swipeText.style.opacity = 1 - (currentX / maxDrag);
    };

    // Helper: End drag
    const endDrag = () => {
        if (!isDragging) return;
        isDragging = false;
        thumb.style.transition = 'transform 0.3s ease';
        swipeText.style.transition = 'opacity 0.3s ease';

        // Threshold for success (Dragged at least 75% of the way)
        if (currentX > maxDrag * 0.75) {
            // Success: Snap to end and cancel SOS
            currentX = maxDrag;
            thumb.style.transform = `translateX(${currentX}px)`;
            
            // Provide a tiny delay for visual completion before redirecting
            setTimeout(() => {
                cancelSOS();
            }, 200);
            
        } else {
            // Failure: Snap back to start
            currentX = 0;
            thumb.style.transform = `translateX(0px)`;
            swipeText.style.opacity = 1;
        }
    };

    // Touch Events (Mobile)
    thumb.addEventListener('touchstart', startDrag, { passive: true });
    document.addEventListener('touchmove', onDrag, { passive: true });
    document.addEventListener('touchend', endDrag);

    // Mouse Events (Desktop testing)
    thumb.addEventListener('mousedown', startDrag);
    document.addEventListener('mousemove', onDrag);
    document.addEventListener('mouseup', endDrag);

    // Support "Tap to cancel" (Clicking anywhere on the container background)
    container.addEventListener('click', (e) => {
        if (e.target !== thumb && !isDragging && currentX === 0) {
            cancelSOS();
        }
    });
}