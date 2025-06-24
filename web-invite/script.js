// Get invite code from URL parameters
const urlParams = new URLSearchParams(window.location.search);
const inviteCode = urlParams.get('code');

console.log('🔍 Debug: Invite code from URL:', inviteCode);

// Store invite code globally for delayed loading
window.inviteCode = inviteCode;

if (!inviteCode) {
    showError('Invalid invitation link');
} else {
    // Check if Firebase is already ready
    if (window.firebaseReady) {
        console.log('🚀 Firebase ready, starting data load for invite code:', inviteCode);
        loadBetDataFromFirebase(inviteCode);
    } else {
        console.log('⏳ Firebase not ready yet, waiting...');
        // Wait for Firebase to be ready
        waitForFirebase();
    }
}

function waitForFirebase() {
    console.log('⏳ Starting to wait for Firebase...');
    const checkInterval = setInterval(() => {
        console.log('⏳ Checking if Firebase is ready...', window.firebaseReady);
        if (window.firebaseReady) {
            console.log('✅ Firebase is now ready, starting data load');
            clearInterval(checkInterval);
            loadBetDataFromFirebase(window.inviteCode);
        }
    }, 100);
    
    // Timeout after 10 seconds
    setTimeout(() => {
        clearInterval(checkInterval);
        if (!window.firebaseReady) {
            console.error('❌ Firebase failed to initialize within 10 seconds');
            showError('Failed to connect to database. Please try again.');
        }
    }, 10000);
}

async function loadBetDataFromFirebase(inviteCode) {
    try {
        console.log('📡 Connecting to Firebase...');
        showLoading(true);
        
        // Check if Firebase is available
        if (!window.firebaseDb) {
            throw new Error('Firebase not initialized');
        }
        
        console.log('🔍 Querying Firestore for invite code:', inviteCode);
        
        // Query Firestore for the bet with this invite code
        const betsRef = window.firebaseDb.collection('bets');
        const q = betsRef.where('inviteCode', '==', inviteCode);
        const querySnapshot = await q.get();
        
        console.log('📊 Query result:', querySnapshot.size, 'bets found');
        
        if (querySnapshot.empty) {
            console.log('❌ No bet found with invite code:', inviteCode);
            showError('Bet not found or invite code has expired');
            return;
        }
        
        const betDoc = querySnapshot.docs[0];
        const betData = betDoc.data();
        
        console.log('📋 Bet data retrieved:', betData);
        
        // Check if invite code has expired
        if (betData.inviteCodeExpiry) {
            const expiryDate = betData.inviteCodeExpiry.toDate();
            const now = new Date();
            
            console.log('⏰ Expiry check:', { expiryDate, now, isExpired: now > expiryDate });
            
            if (now > expiryDate) {
                showError('This invitation has expired');
                return;
            }
        }
        
        // Check if bet is already joined
        if (betData.isJoined) {
            console.log('❌ Bet already joined');
            showError('This bet has already been joined');
            return;
        }
        
        console.log('🎁 Getting reward count...');
        
        // Get reward count
        const rewardsRef = window.firebaseDb.collection('rewards');
        const rewardsQuery = rewardsRef.where('betId', '==', betDoc.id);
        const rewardsSnapshot = await rewardsQuery.get();
        const rewardCount = rewardsSnapshot.size;
        
        console.log('🎁 Reward count:', rewardCount);
        
        // Get the first reward details (invite bets start with 1 reward)
        let rewardData = null;
        if (!rewardsSnapshot.empty) {
            const rewardDoc = rewardsSnapshot.docs[0];
            rewardData = rewardDoc.data();
            console.log('🎁 Reward data:', rewardData);
        }
        
        // Validate reward data
        if (!rewardData || !rewardData.title || !rewardData.category) {
            console.warn('⚠️ Invalid or missing reward data:', rewardData);
            rewardData = {
                title: 'Mystery Reward',
                category: 'selfCare'
            };
        }
        
        // Format the data for display
        const displayData = {
            challengeText: betData.challengeText,
            frequency: betData.frequency === 'daily' ? 'Daily' : 'Weekly',
            duration: `${betData.durationInWeeks} ${betData.durationInWeeks === 1 ? 'week' : 'weeks'}`,
            category: formatCategory(betData.category),
            rewardTitle: rewardData.title,
            rewardCategory: formatRewardCategory(rewardData.category),
            expiryTime: formatExpiryTime(betData.inviteCodeExpiry),
            creatorId: betData.creatorId,
            betId: betDoc.id
        };
        
        console.log('🎨 Formatted display data:', displayData);
        
        // Update UI with real bet data
        updateUI(displayData);
        
        console.log('✅ UI updated successfully');
        console.log('🎁 Reward display updated:', {
            title: displayData.rewardTitle,
            category: displayData.rewardCategory
        });
        
        // Track successful page view
        trackEvent('invite_page_view', { 
            inviteCode,
            betId: betDoc.id,
            category: betData.category,
            frequency: betData.frequency
        });
        
    } catch (error) {
        console.error('❌ Error loading bet data:', error);
        console.error('❌ Error details:', {
            message: error.message,
            code: error.code,
            stack: error.stack
        });
        showError(`Failed to load bet information: ${error.message}`);
    } finally {
        showLoading(false);
    }
}

function formatCategory(category) {
    const categories = {
        'fitness': 'Fitness',
        'health': 'Health',
        'learning': 'Learning',
        'productivity': 'Productivity',
        'social': 'Social',
        'creativity': 'Creativity',
        'finance': 'Finance',
        'other': 'Other'
    };
    return categories[category] || 'Other';
}

function formatRewardCategory(category) {
    const rewardCategories = {
        'selfCare': 'Self Care',
        'adventure': 'Adventure',
        'experience': 'Experience',
        'lifestyle': 'Lifestyle',
        'celebration': 'Celebration',
        'cash': 'Cash'
    };
    return rewardCategories[category] || 'Self Care';
}

function formatExpiryTime(expiryDate) {
    if (!expiryDate) return '48 hours';
    
    const expiry = expiryDate.toDate();
    const now = new Date();
    const diffMs = expiry - now;
    const diffHours = Math.ceil(diffMs / (1000 * 60 * 60));
    
    if (diffHours <= 0) return 'Expired';
    if (diffHours < 24) return `${diffHours} hours`;
    if (diffHours < 48) return `${Math.ceil(diffHours / 24)} day`;
    return `${Math.ceil(diffHours / 24)} days`;
}

function updateUI(betData) {
    document.getElementById('challengeText').textContent = betData.challengeText;
    document.getElementById('frequency').textContent = betData.frequency;
    document.getElementById('duration').textContent = betData.duration;
    document.getElementById('category').textContent = betData.category;
    document.getElementById('rewardTitle').textContent = betData.rewardTitle;
    
    const rewardCategoryElement = document.getElementById('rewardCategory');
    rewardCategoryElement.textContent = betData.rewardCategory;
    
    // Apply category-specific styling
    rewardCategoryElement.className = 'reward-category';
    const categoryClass = betData.rewardCategory.toLowerCase().replace(' ', '-');
    rewardCategoryElement.classList.add(categoryClass);
    
    document.getElementById('expiryTime').textContent = betData.expiryTime;
    
    // Update invite code display
    document.getElementById('inviteCodeText').textContent = inviteCode;
    
    // Store bet data for join function
    window.currentBetData = betData;
}

function copyInviteCode() {
    const inviteCodeText = document.getElementById('inviteCodeText').textContent;
    const copyFeedback = document.getElementById('copyFeedback');
    
    // Use the modern Clipboard API if available
    if (navigator.clipboard && window.isSecureContext) {
        navigator.clipboard.writeText(inviteCodeText).then(() => {
            showCopyFeedback('Copied to clipboard!', true);
        }).catch(() => {
            // Fallback to older method
            fallbackCopyTextToClipboard(inviteCodeText);
        });
    } else {
        // Fallback for older browsers or non-secure contexts
        fallbackCopyTextToClipboard(inviteCodeText);
    }
    
    // Track copy event
    trackEvent('invite_code_copied', { 
        inviteCode,
        betId: window.currentBetData?.betId 
    });
}

function fallbackCopyTextToClipboard(text) {
    const textArea = document.createElement('textarea');
    textArea.value = text;
    textArea.style.position = 'fixed';
    textArea.style.left = '-999999px';
    textArea.style.top = '-999999px';
    document.body.appendChild(textArea);
    textArea.focus();
    textArea.select();
    
    try {
        const successful = document.execCommand('copy');
        if (successful) {
            showCopyFeedback('Copied to clipboard!', true);
        } else {
            showCopyFeedback('Failed to copy', false);
        }
    } catch (err) {
        showCopyFeedback('Failed to copy', false);
    }
    
    document.body.removeChild(textArea);
}

function showCopyFeedback(message, isSuccess) {
    const copyFeedback = document.getElementById('copyFeedback');
    copyFeedback.textContent = message;
    copyFeedback.style.color = isSuccess ? '#43A047' : '#E53935';
    copyFeedback.classList.add('show');
    
    // Hide feedback after 2 seconds
    setTimeout(() => {
        copyFeedback.classList.remove('show');
    }, 2000);
}

function showLoading(show) {
    const button = document.getElementById('joinButton');
    const loading = document.getElementById('loading');
    
    if (show) {
        button.style.display = 'none';
        loading.style.display = 'block';
    } else {
        button.style.display = 'flex';
        loading.style.display = 'none';
    }
}

function joinBet() {
    if (!window.currentBetData) {
        showError('Bet data not loaded');
        return;
    }
    
    const button = document.getElementById('joinButton');
    const loading = document.getElementById('loading');
    const error = document.getElementById('error');

    // Hide any previous error
    error.style.display = 'none';

    // Show loading state
    button.style.display = 'none';
    loading.style.display = 'block';

    // Try to open the BetPot app with the invite code
    const appUrl = `betpot://join?code=${inviteCode}`;
    const fallbackUrl = `https://betpot.app/join?code=${inviteCode}`;

    // Track join attempt
    trackEvent('join_button_click', { 
        inviteCode,
        betId: window.currentBetData.betId,
        category: window.currentBetData.category,
        frequency: window.currentBetData.frequency
    });

    // Try to open the app
    window.location.href = appUrl;

    // If the app doesn't open within 2 seconds, show instructions
    setTimeout(() => {
        loading.style.display = 'none';
        button.style.display = 'flex';
        
        // Check if we're still on the same page (app didn't open)
        if (document.visibilityState !== 'hidden') {
            showError('BetPot app not found. Please install the app first.');
        }
    }, 2000);
}

function showError(message) {
    const error = document.getElementById('error');
    error.textContent = message;
    error.style.display = 'block';
    
    // Track error
    trackEvent('invite_page_error', { 
        inviteCode,
        error: message 
    });
}

// Handle page visibility changes (when app opens)
document.addEventListener('visibilitychange', () => {
    if (document.visibilityState === 'hidden') {
        // App opened successfully
        console.log('BetPot app opened');
        trackEvent('app_opened', { inviteCode });
    }
});

// Analytics tracking function
function trackEvent(eventName, parameters = {}) {
    // In a real implementation, you might want to send analytics
    // to Google Analytics, Firebase Analytics, or similar
    console.log('Analytics Event:', eventName, parameters);
    
    // You can also send to Firebase Analytics if configured
    if (window.gtag) {
        window.gtag('event', eventName, parameters);
    }
} 