package com.doomscroll.blocker.doomscroll_blocker

import android.accessibilityservice.AccessibilityService
import android.annotation.SuppressLint
import android.app.ActivityManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Rect
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.DisplayMetrics
import android.util.Log
import android.view.Gravity
import android.view.LayoutInflater
import android.view.View
import android.view.WindowInsets
import android.view.WindowManager
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import kotlin.math.abs

class BlockerAccessibilityService : AccessibilityService() {

    companion object {
        private const val TAG = "BlockerAccessibility"
        private const val PREFS_NAME = "blocker_prefs"
        private const val KEY_SERVICE_ENABLED = "service_enabled"
        private const val KEY_USER_EXPLICIT_STATE = "user_explicit_service_state"
        private const val KEY_BLOCK_REELS = "block_reels"
        private const val KEY_BLOCK_YOUTUBE = "block_youtube"
        private const val KEY_BLOCK_FOR_YOU = "block_for_you"
        private const val KEY_BLOCK_CHAT_REELS = "block_chat_reels"
        private const val KEY_MAX_REELS_BEFORE_BLOCK = "max_reels_before_block"

        private const val INSTAGRAM_PACKAGE = "com.instagram.android"
        private const val YOUTUBE_PACKAGE = "com.google.android.youtube"
        private const val YOUTUBE_MUSIC_PACKAGE = "com.google.android.apps.youtube.music"

        private const val SCAN_THROTTLE_MS = 140L
        private const val PAGER_INCREMENT_COOLDOWN_MS = 500L
        private const val SIG_INCREMENT_COOLDOWN_MS = 700L
        private const val SIG_SYNC_WINDOW_MS = 1200L
        private const val SCROLL_RECENCY_WINDOW_MS = 2500L
        private const val EXIT_COOLDOWN_MS = 900L
        private const val WATCHDOG_INTERVAL_MS = 600L
        private const val MAX_NAV_BFS_NODES = 120
        private const val MAX_CONTENT_SCAN_NODES = 220
        private const val MAX_SCAN_DEPTH = 22

        private val FULLSCREEN_REELS_VIEW_IDS = listOf(
            "com.instagram.android:id/clips_viewer_view_pager",
            "com.instagram.android:id/clips_viewer_root",
            "com.instagram.android:id/clips_root",
            "com.instagram.android:id/clips_swipe_refresh_container"
        )

        private val PLAYER_REELS_VIEW_IDS = listOf(
            "com.instagram.android:id/clips_video_container",
            "com.instagram.android:id/clips_media_container",
            "com.instagram.android:id/clips_video_player"
        )

        private val EXPLORE_EXACT_VIEW_IDS = listOf(
            "com.instagram.android:id/explore_grid",
            "com.instagram.android:id/explore_recycler_view",
            "com.instagram.android:id/discovery_grid_recycler_view",
            "com.instagram.android:id/explore_pager"
        )

        private val STORY_VIEWER_IDS = listOf(
            "com.instagram.android:id/story_viewer",
            "com.instagram.android:id/reel_viewer_root",
            "com.instagram.android:id/reel_viewer_container",
            "com.instagram.android:id/reel_viewer_progress_bar",
            "com.instagram.android:id/story_progress_bar"
        )

        private val CHAT_REEL_EXACT_VIEW_IDS = listOf(
            "com.instagram.android:id/direct_reel_share_container",
            "com.instagram.android:id/clips_share_container",
            "com.instagram.android:id/direct_clips_share",
            "com.instagram.android:id/direct_xma_clips"
        )

        private val MODAL_SHEET_IDS = listOf(
            "com.instagram.android:id/comment_composer_parent",
            "com.instagram.android:id/comments_list",
            "com.instagram.android:id/direct_share_sheet_grid_view",
            "com.instagram.android:id/bottom_sheet_container",
            "com.instagram.android:id/bottom_sheet_drag_handle"
        )

        private val SEARCH_INPUT_IDS = listOf(
            "com.instagram.android:id/action_bar_search_edit_text",
            "com.instagram.android:id/search_edit_text"
        )

        private val REELS_RESOURCE_TOKENS = listOf(
            "clips_viewer", "clips_root", "clips_swipe", "reels_viewer"
        )

        private val TAB_ID_SPECS = listOf(
            "com.instagram.android:id/clips_tab" to BottomTab.REELS,
            "com.instagram.android:id/search_tab" to BottomTab.EXPLORE,
            "com.instagram.android:id/feed_tab" to BottomTab.OTHER,
            "com.instagram.android:id/creation_tab" to BottomTab.OTHER,
            "com.instagram.android:id/profile_tab" to BottomTab.OTHER
        )
    }

    private enum class BottomTab {
        NONE, REELS, EXPLORE, OTHER
    }

    private data class BottomNavResult(
        val selectedTab: BottomTab,
        val tabBarTop: Int,
        val hasVisibleTabBar: Boolean
    )

    private var prefs: SharedPreferences? = null
    private val handler = Handler(Looper.getMainLooper())

    private var windowManager: WindowManager? = null
    private var overlayView: View? = null
    private var currentParams: WindowManager.LayoutParams? = null
    private var currentBounds: Rect? = null
    private var currentBlockType: String? = null
    private var isOverlayShowing = false

    // Session & Reels counting state
    private var isInInstagram = false
    private var isInYouTube = false
    private var isInReelsFeed = false
    private var reelCount = 0
    private var lastReelSignature: String? = null
    private var lastPagerIndex = -1
    private var lastReelIncrementTimeMs = 0L
    private var pendingSignatureSyncUntilMs = 0L
    private var observedScrollEventInReels = false
    private var lastScrollCandidateTimeMs = 0L
    private var latestSettledPagerIndex = -1
    private var latestPagerIndexTimeMs = 0L

    private var suppressPackage: String? = null
    private var suppressUntilMs = 0L

    private var lastScanTimeMs = 0L
    private var trailingScanScheduled = false
    private var trailingScanRunnable: Runnable? = null
    private var delayedSwitchCheckRunnable: Runnable? = null
    private var watchdogScheduled = false

    private val watchdogRunnable = object : Runnable {
        override fun run() {
            watchdogScheduled = false
            if (!isServiceEnabled()) {
                removeOverlay()
                resetAllAppSessions()
                return
            }
            if (!isOverlayShowing && !isInInstagram && !isInYouTube) {
                return
            }
            val activePkg = rootInActiveWindow?.packageName?.toString()
            if (activePkg != null && !isMonitoredPackage(activePkg) && activePkg != packageName) {
                removeOverlay()
                resetAllAppSessions()
                return
            }
            scheduleWatchdog()
        }
    }

    private val prefsListener = SharedPreferences.OnSharedPreferenceChangeListener { _, key ->
        handler.post {
            if (!isServiceEnabled()) {
                removeOverlay()
                resetAllAppSessions()
                return@post
            }
            if (key == KEY_MAX_REELS_BEFORE_BLOCK) {
                reelCount = 0
                lastReelSignature = null
                lastPagerIndex = -1
                isInReelsFeed = false
            }
            if (isInInstagram) {
                triggerInstagramScanNow()
            } else if (isInYouTube) {
                handleYouTubeActive()
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs?.registerOnSharedPreferenceChangeListener(prefsListener)
        Log.d(TAG, "Accessibility Service Created")
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        Log.d(TAG, "Accessibility Service Connected")
        Toast.makeText(this, "ZenScroll Shield Ready", Toast.LENGTH_SHORT).show()
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return

        if (!hasExplicitServicePreference()) {
            prefs?.edit()?.putBoolean(KEY_SERVICE_ENABLED, true)?.apply()
        }

        if (!isServiceEnabled()) {
            removeOverlay()
            resetAllAppSessions()
            return
        }

        val eventType = event.eventType
        val eventPkg = event.packageName?.toString()

        // Fast short-circuit for noisy non-window events from unrelated apps (zero IPC overhead)
        if (eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED && !isMonitoredPackage(eventPkg)) {
            return
        }

        val root = rootInActiveWindow
        val activePkg = root?.packageName?.toString()

        // Ignore interaction events originating from our own overlay button/view
        if (activePkg == packageName || eventPkg == packageName) {
            return
        }

        // Resolve authoritative foreground package: prefer rootInActiveWindow so transient popups/IMEs
        // do not reset Instagram state while Instagram remains the active window.
        val resolvedPkg = when {
            isMonitoredPackage(activePkg) -> activePkg!!
            activePkg == null -> {
                if (eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
                    scheduleDelayedForegroundCheck(eventPkg)
                }
                return
            }
            else -> activePkg
        }

        // If a launch window-state event for a monitored app arrives just before root switches
        if (activePkg != eventPkg &&
            eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED &&
            isMonitoredPackage(eventPkg)
        ) {
            scheduleDelayedForegroundCheck(eventPkg)
        }

        when (resolvedPkg) {
            YOUTUBE_PACKAGE, YOUTUBE_MUSIC_PACKAGE -> {
                cancelTrailingScan()
                if (isInInstagram) {
                    resetInstagramSession()
                }
                isInYouTube = true
                handleYouTubeActive()
                scheduleWatchdog()
            }
            INSTAGRAM_PACKAGE -> {
                isInYouTube = false
                if (!isInInstagram) {
                    isInInstagram = true
                    resetReelsCounters()
                }
                if (eventType == AccessibilityEvent.TYPE_VIEW_SCROLLED) {
                    recordScrollEventIfReelsPager(event)
                }
                val immediate = eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED ||
                    eventType == AccessibilityEvent.TYPE_VIEW_SELECTED ||
                    (eventType == AccessibilityEvent.TYPE_VIEW_SCROLLED &&
                        latestSettledPagerIndex >= 0 &&
                        latestSettledPagerIndex != lastPagerIndex)
                scheduleInstagramScanThrottled(immediate = immediate)
                scheduleWatchdog()
            }
            else -> {
                // Ignore transient IME / input-method window announcements if active window changed briefly
                if (isInputMethodPackage(resolvedPkg) || isToastOrTransientOverlay(event)) {
                    scheduleDelayedForegroundCheck(null)
                    return
                }
                cancelTrailingScan()
                removeOverlay()
                resetAllAppSessions()
            }
        }
    }

    private fun scheduleDelayedForegroundCheck(hintPkg: String?) {
        delayedSwitchCheckRunnable?.let { handler.removeCallbacks(it) }
        val runnable = Runnable {
            if (!isServiceEnabled()) {
                removeOverlay()
                resetAllAppSessions()
                return@Runnable
            }
            val delayedPkg = rootInActiveWindow?.packageName?.toString()
            when {
                delayedPkg == YOUTUBE_PACKAGE || delayedPkg == YOUTUBE_MUSIC_PACKAGE -> {
                    if (isInInstagram) resetInstagramSession()
                    isInYouTube = true
                    handleYouTubeActive()
                    scheduleWatchdog()
                }
                delayedPkg == INSTAGRAM_PACKAGE -> {
                    isInYouTube = false
                    if (!isInInstagram) {
                        isInInstagram = true
                        resetReelsCounters()
                    }
                    triggerInstagramScanNow()
                    scheduleWatchdog()
                }
                delayedPkg != null && delayedPkg != packageName && !isInputMethodPackage(delayedPkg) -> {
                    removeOverlay()
                    resetAllAppSessions()
                }
                hintPkg == YOUTUBE_PACKAGE || hintPkg == YOUTUBE_MUSIC_PACKAGE -> {
                    // Nothing active yet
                }
            }
        }
        delayedSwitchCheckRunnable = runnable
        handler.postDelayed(runnable, 120L)
    }

    private fun recordScrollEventIfReelsPager(event: AccessibilityEvent) {
        val now = System.currentTimeMillis()
        val fromIdx = event.fromIndex
        val toIdx = event.toIndex
        val source = event.source

        var looksLikeReelsPager = false
        if (source != null) {
            try {
                val resId = source.viewIdResourceName?.lowercase() ?: ""
                val screenBounds = getRealScreenBounds()
                val bounds = Rect()
                source.getBoundsInScreen(bounds)
                val largeVerticalContainer =
                    bounds.width() >= (screenBounds.width() * 0.65f).toInt() &&
                        bounds.height() >= (screenBounds.height() * 0.55f).toInt()
                val isNotCommentOrShareSheet =
                    !resId.contains("comment") && !resId.contains("share") && !resId.contains("search")
                if (largeVerticalContainer && isNotCommentOrShareSheet) {
                    val isPagerNode = resId.contains("clips_viewer") ||
                        resId.contains("view_pager") ||
                        resId.contains("pager") ||
                        (source.className?.toString()?.contains("ViewPager") == true) ||
                        (source.className?.toString()?.contains("RecyclerView") == true &&
                            isInReelsFeed)
                    if (isPagerNode) {
                        looksLikeReelsPager = true
                    }
                }
            } finally {
                recycleNode(source)
            }
        } else if (isInReelsFeed) {
            looksLikeReelsPager = true
        }

        if (!looksLikeReelsPager) return

        observedScrollEventInReels = true
        lastScrollCandidateTimeMs = now
        if (fromIdx >= 0 && (toIdx < 0 || fromIdx == toIdx)) {
            latestSettledPagerIndex = fromIdx
            latestPagerIndexTimeMs = now
        }
    }

    private fun isMonitoredPackage(pkg: String?): Boolean {
        return pkg == INSTAGRAM_PACKAGE || pkg == YOUTUBE_PACKAGE || pkg == YOUTUBE_MUSIC_PACKAGE
    }

    private fun isInputMethodPackage(pkg: String): Boolean {
        val lower = pkg.lowercase()
        return lower.contains("inputmethod") ||
            lower.contains("keyboard") ||
            lower.contains("gboard") ||
            lower.contains("swiftkey")
    }

    private fun isToastOrTransientOverlay(event: AccessibilityEvent): Boolean {
        val cls = event.className?.toString()?.lowercase() ?: ""
        return cls.contains("toast") || cls.contains("popupwindow")
    }

    private fun hasExplicitServicePreference(): Boolean {
        return prefs?.contains(KEY_USER_EXPLICIT_STATE) == true
    }

    private fun isServiceEnabled(): Boolean {
        return prefs?.getBoolean(KEY_SERVICE_ENABLED, false) == true
    }

    private fun isSuppressedFor(pkg: String): Boolean {
        return suppressPackage == pkg && System.currentTimeMillis() < suppressUntilMs
    }

    private fun handleYouTubeActive() {
        if (prefs?.getBoolean(KEY_BLOCK_YOUTUBE, true) != true) {
            removeOverlay()
            return
        }
        if (isSuppressedFor(YOUTUBE_PACKAGE)) {
            return
        }
        val safeRect = getSafeContentRect(getRealScreenBounds())
        showOrUpdateOverlay(safeRect, "YOUTUBE")
    }

    /**
     * Leading + trailing throttle (never starves during continuous Reels scrolling or video playback).
     */
    private fun scheduleInstagramScanThrottled(immediate: Boolean) {
        val now = System.currentTimeMillis()
        if (isSuppressedFor(INSTAGRAM_PACKAGE)) return

        if (immediate || now - lastScanTimeMs >= SCAN_THROTTLE_MS) {
            cancelTrailingScan()
            triggerInstagramScanNow()
            return
        }

        if (!trailingScanScheduled) {
            trailingScanScheduled = true
            val delay = (SCAN_THROTTLE_MS - (now - lastScanTimeMs)).coerceAtLeast(30L)
            val runnable = Runnable {
                trailingScanScheduled = false
                triggerInstagramScanNow()
            }
            trailingScanRunnable = runnable
            handler.postDelayed(runnable, delay)
        }
    }

    private fun cancelTrailingScan() {
        trailingScanRunnable?.let { handler.removeCallbacks(it) }
        trailingScanScheduled = false
    }

    private fun scheduleWatchdog() {
        if (!watchdogScheduled) {
            watchdogScheduled = true
            handler.postDelayed(watchdogRunnable, WATCHDOG_INTERVAL_MS)
        }
    }

    private fun triggerInstagramScanNow() {
        if (!isServiceEnabled() || isSuppressedFor(INSTAGRAM_PACKAGE)) {
            return
        }
        val root = rootInActiveWindow ?: return
        val rootPkg = root.packageName?.toString()
        if (rootPkg != INSTAGRAM_PACKAGE) {
            if (rootPkg != null && rootPkg != packageName && !isMonitoredPackage(rootPkg)) {
                removeOverlay()
                resetInstagramSession()
            }
            return
        }
        lastScanTimeMs = System.currentTimeMillis()
        scanInstagramScreen(root)
    }

    private fun scanInstagramScreen(root: AccessibilityNodeInfo) {
        val blockReels = prefs?.getBoolean(KEY_BLOCK_REELS, true) == true
        val blockForYou = prefs?.getBoolean(KEY_BLOCK_FOR_YOU, true) == true
        val blockChatReels = prefs?.getBoolean(KEY_BLOCK_CHAT_REELS, true) == true
        val maxReelsBeforeBlock = (prefs?.getInt(KEY_MAX_REELS_BEFORE_BLOCK, 0) ?: 0).coerceAtLeast(0)

        if (!blockReels && !blockForYou && !blockChatReels) {
            resetCurrentReelsViewState()
            removeOverlay()
            return
        }

        val screenBounds = getRealScreenBounds()
        val safeRect = getSafeContentRect(screenBounds)
        val density = resources.displayMetrics.density

        // Preserve Stories completely unless a full-screen Clips viewer is explicitly on top
        val hasStoryViewer = STORY_VIEWER_IDS.any { hasVisibleViewId(root, it) }
        val hasClipsPager = FULLSCREEN_REELS_VIEW_IDS.any { id ->
            val rect = findLargestVisibleById(root, id)
            rect != null && rect.width() >= (safeRect.width() * 0.75f).toInt() &&
                rect.height() >= (safeRect.height() * 0.60f).toInt()
        }
        if (hasStoryViewer && !hasClipsPager) {
            resetCurrentReelsViewState()
            removeOverlay()
            return
        }

        // 1. Identify active bottom navigation tab accurately without burning nodes in grids
        val bottomNav = findBottomNavSelection(root, screenBounds)

        // 2. When on Explore tab, Explore ("For You") owns the screen — never let inline Explore Reel
        //    cards hijack Reels counting or bypass Explore blocking.
        if (bottomNav.selectedTab == BottomTab.EXPLORE) {
            resetCurrentReelsViewState()
            if (blockForYou && !isSearchInputActive(root)) {
                val exploreRect = computeExploreOverlayRect(root, safeRect, screenBounds, bottomNav.tabBarTop, density)
                showOrUpdateOverlay(exploreRect, "FOR_YOU")
            } else {
                removeOverlay()
            }
            return
        }

        // 3. When on Home Feed / Profile / Creation tab, inline videos are NOT the Reels feed.
        if (bottomNav.selectedTab == BottomTab.OTHER && !hasClipsPager) {
            resetCurrentReelsViewState()
            removeOverlay()
            return
        }

        // 4. Reels detection (Reels bottom tab OR full-screen Reels viewer opened from Feed/DM/Explore)
        val isReelsTabSelected = bottomNav.selectedTab == BottomTab.REELS &&
            bottomNav.tabBarTop > safeRect.top + 150
        val fullScreenReelsRect = if (isReelsTabSelected) {
            Rect(0, safeRect.top, screenBounds.width(), minOf(bottomNav.tabBarTop, safeRect.bottom))
        } else if (bottomNav.selectedTab == BottomTab.NONE || hasClipsPager) {
            findFullScreenReelsRect(root, safeRect, screenBounds, bottomNav)
        } else {
            null
        }

        if (fullScreenReelsRect != null) {
            if (blockReels) {
                handleReelsScreen(root, fullScreenReelsRect, maxReelsBeforeBlock)
            } else {
                removeOverlay()
            }
            return
        } else {
            resetCurrentReelsViewState()
        }

        // 5. Explore fallback when bottom tab bar was hidden or temporarily obscured (still not searching)
        if (blockForYou && !isSearchInputActive(root)) {
            val exploreGridRect = findVisibleExploreGridRect(root, safeRect)
            if (exploreGridRect != null) {
                val bottomLimit = if (bottomNav.hasVisibleTabBar) {
                    minOf(bottomNav.tabBarTop, safeRect.bottom)
                } else {
                    safeRect.bottom
                }
                val topLimit = findTopSearchBarBottom(root, safeRect)
                    ?: maxOf(safeRect.top, exploreGridRect.top)
                val finalExploreRect = if (bottomLimit > topLimit + 150) {
                    Rect(0, topLimit, screenBounds.width(), bottomLimit)
                } else {
                    Rect(0, safeRect.top, screenBounds.width(), bottomLimit)
                }
                showOrUpdateOverlay(finalExploreRect, "FOR_YOU")
                return
            }
        }

        // 6. DM Chat Reels detection (when in Direct Messages with no bottom nav bar)
        if (blockChatReels && !bottomNav.hasVisibleTabBar) {
            val chatReelMatch = findFirstVisibleByIds(root, CHAT_REEL_EXACT_VIEW_IDS, minSizePx = 150)
            if (chatReelMatch != null) {
                val clamped = clampToSafeRect(chatReelMatch, safeRect)
                if (clamped != null) {
                    showOrUpdateOverlay(clamped, "CHAT_REEL")
                    return
                }
            }
        }

        removeOverlay()
    }

    private fun handleReelsScreen(
        root: AccessibilityNodeInfo,
        reelRect: Rect,
        maxReelsBeforeBlock: Int
    ) {
        val now = System.currentTimeMillis()

        // If already exceeded limit, keep overlay locked in place regardless of sheets/events
        if (isInReelsFeed && reelCount > maxReelsBeforeBlock) {
            showOrUpdateOverlay(reelRect, "REEL")
            return
        }

        // Do not advance counter while comments/share/options sheet is covering the Reel
        if (isModalOrSheetOpen(root)) {
            removeOverlay()
            return
        }

        val sig = extractActiveReelSignature(root, reelRect)
        val pagerIdx = if (now - latestPagerIndexTimeMs <= 1000L) latestSettledPagerIndex else -1

        if (!isInReelsFeed) {
            // Entering Reels feed (Reel #1 on fresh session, or continuing current Instagram session)
            isInReelsFeed = true
            reelCount += 1
            lastReelSignature = sig
            lastPagerIndex = pagerIdx
            lastReelIncrementTimeMs = now
            pendingSignatureSyncUntilMs = now + SIG_SYNC_WINDOW_MS
        } else {
            // Priority A: Forward page snap from ViewPager / RecyclerView
            if (pagerIdx >= 0 && lastPagerIndex >= 0 && pagerIdx > lastPagerIndex) {
                if (now - lastReelIncrementTimeMs >= PAGER_INCREMENT_COOLDOWN_MS) {
                    reelCount += 1
                    lastPagerIndex = pagerIdx
                    lastReelIncrementTimeMs = now
                    pendingSignatureSyncUntilMs = now + SIG_SYNC_WINDOW_MS
                    if (sig != null) lastReelSignature = sig
                }
            } else if (pagerIdx >= 0 && lastPagerIndex < 0) {
                // First pager index observed mid-session: anchor it, check signature delta below
                lastPagerIndex = pagerIdx
                if (sig != null && sig != lastReelSignature &&
                    now > pendingSignatureSyncUntilMs &&
                    now - lastReelIncrementTimeMs >= SIG_INCREMENT_COOLDOWN_MS
                ) {
                    reelCount += 1
                    lastReelSignature = sig
                    lastReelIncrementTimeMs = now
                    pendingSignatureSyncUntilMs = now + SIG_SYNC_WINDOW_MS
                }
            } else if (pagerIdx >= 0 && pagerIdx < lastPagerIndex) {
                // User scrolled back up to an earlier reel; re-anchor index without penalizing
                lastPagerIndex = pagerIdx
                if (sig != null) lastReelSignature = sig
            } else if (sig != null && sig != lastReelSignature) {
                // Priority B: Active Reel metadata changed
                if (now <= pendingSignatureSyncUntilMs) {
                    // Async caption/author binding finishing right after the swipe already counted above
                    lastReelSignature = sig
                } else {
                    val hasRecentScroll = !observedScrollEventInReels ||
                        (now - lastScrollCandidateTimeMs <= SCROLL_RECENCY_WINDOW_MS)
                    if (hasRecentScroll && now - lastReelIncrementTimeMs >= SIG_INCREMENT_COOLDOWN_MS) {
                        reelCount += 1
                        lastReelSignature = sig
                        lastReelIncrementTimeMs = now
                    }
                }
            }
        }

        if (reelCount > maxReelsBeforeBlock) {
            showOrUpdateOverlay(reelRect, "REEL")
        } else {
            removeOverlay()
        }
    }

    private fun extractActiveReelSignature(root: AccessibilityNodeInfo, reelRect: Rect): String? {
        val parts = LinkedHashSet<String>()
        var visited = 0
        val topMin = reelRect.top + (reelRect.height() * 0.35f).toInt()
        val bottomMax = reelRect.bottom

        fun collect(node: AccessibilityNodeInfo, depth: Int) {
            if (visited >= MAX_CONTENT_SCAN_NODES || depth > MAX_SCAN_DEPTH || parts.size >= 5) return
            visited++
            if (!node.isVisibleToUser) return

            val resId = node.viewIdResourceName?.lowercase() ?: ""
            // Skip bottom nav bar and modal/comment sheets
            if (resId.endsWith(":id/tab_bar") || resId.contains("comment") || resId.contains("share_sheet")) {
                return
            }

            val bounds = Rect()
            node.getBoundsInScreen(bounds)
            val isBottomOverlayMetadata = bounds.bottom >= topMin && bounds.top <= bottomMax

            val rawDesc = node.contentDescription?.toString()?.trim() ?: ""
            val rawText = node.text?.toString()?.trim() ?: ""

            // Look for Reels media container description or author/audio/caption nodes
            val isCandidateId = resId.contains("author") ||
                resId.contains("username") ||
                resId.contains("caption") ||
                resId.contains("audio") ||
                resId.contains("music") ||
                resId.contains("clips_viewer") ||
                resId.contains("clips_media") ||
                resId.contains("clips_video")

            val rawCandidate = when {
                isCandidateId && rawText.isNotEmpty() -> rawText
                isCandidateId && rawDesc.isNotEmpty() -> rawDesc
                isBottomOverlayMetadata && rawDesc.startsWith("Reel by ", ignoreCase = true) -> rawDesc
                isBottomOverlayMetadata && rawDesc.startsWith("Video by ", ignoreCase = true) -> rawDesc
                else -> ""
            }

            if (rawCandidate.isNotEmpty()) {
                val normalized = normalizeReelToken(rawCandidate)
                if (normalized.isNotEmpty() && !isTransientPlaybackOrActionText(normalized)) {
                    parts.add(normalized)
                }
            }

            for (i in 0 until node.childCount) {
                val child = node.getChild(i) ?: continue
                try {
                    collect(child, depth + 1)
                } finally {
                    recycleNode(child)
                }
            }
        }

        collect(root, 0)
        return if (parts.isEmpty()) null else parts.joinToString("|")
    }

    private fun normalizeReelToken(input: String): String {
        return input.lowercase()
            .replace(Regex("\\s+"), " ")
            .replace(Regex("\\s*\\.\\.\\.\\s*(more|less)$"), "")
            .trim()
            .take(48)
    }

    private fun isTransientPlaybackOrActionText(lower: String): Boolean {
        return lower == "like" ||
            lower == "liked" ||
            lower == "unlike" ||
            lower == "comment" ||
            lower == "share" ||
            lower == "follow" ||
            lower == "following" ||
            lower == "play" ||
            lower == "pause" ||
            lower == "mute" ||
            lower == "unmute" ||
            lower == "audio is muted" ||
            lower == "audio is playing" ||
            lower == "double tap to like" ||
            lower == "more" ||
            lower.matches(Regex("^\\d+[:\\.]\\d+.*"))
    }

    private fun isModalOrSheetOpen(root: AccessibilityNodeInfo): Boolean {
        return MODAL_SHEET_IDS.any { hasVisibleViewId(root, it) }
    }

    private fun computeExploreOverlayRect(
        root: AccessibilityNodeInfo,
        safeRect: Rect,
        screenBounds: Rect,
        tabBarTop: Int,
        density: Float
    ): Rect {
        val searchBarBottom = findTopSearchBarBottom(root, safeRect)
            ?: (safeRect.top + (56 * density).toInt())
        val bottom = minOf(tabBarTop, safeRect.bottom)
        return if (bottom > searchBarBottom + 150) {
            Rect(0, searchBarBottom, screenBounds.width(), bottom)
        } else {
            Rect(0, safeRect.top, screenBounds.width(), bottom)
        }
    }

    private fun findVisibleExploreGridRect(root: AccessibilityNodeInfo, safeRect: Rect): Rect? {
        val minWidth = (safeRect.width() * 0.50f).toInt()
        val minHeight = (safeRect.height() * 0.45f).toInt()
        for (id in EXPLORE_EXACT_VIEW_IDS) {
            val rect = findLargestVisibleById(root, id)
            if (rect != null && rect.width() >= minWidth && rect.height() >= minHeight) {
                return rect
            }
        }
        return null
    }

    private fun findFullScreenReelsRect(
        root: AccessibilityNodeInfo,
        safeRect: Rect,
        screenBounds: Rect,
        bottomNav: BottomNavResult
    ): Rect? {
        val minWidth = (safeRect.width() * 0.75f).toInt()
        val minFullPagerHeight = (safeRect.height() * 0.60f).toInt()

        for (id in FULLSCREEN_REELS_VIEW_IDS) {
            val rect = findLargestVisibleById(root, id)
            if (rect != null && rect.width() >= minWidth && rect.height() >= minFullPagerHeight) {
                val bottom = if (bottomNav.hasVisibleTabBar) {
                    minOf(bottomNav.tabBarTop, safeRect.bottom)
                } else {
                    safeRect.bottom
                }
                return if (bottom > safeRect.top + 150) {
                    Rect(0, safeRect.top, screenBounds.width(), bottom)
                } else null
            }
        }

        // Fallback only when no bottom nav bar is visible (avoid inline feed/Explore cards)
        if (!bottomNav.hasVisibleTabBar) {
            val minPlayerHeight = (safeRect.height() * 0.65f).toInt()
            for (id in PLAYER_REELS_VIEW_IDS) {
                val rect = findLargestVisibleById(root, id)
                if (rect != null && rect.width() >= minWidth && rect.height() >= minPlayerHeight) {
                    return Rect(0, safeRect.top, screenBounds.width(), safeRect.bottom)
                }
            }
            val tokenRect = findLargeClipsContainer(root, safeRect)
            if (tokenRect != null) {
                return Rect(0, safeRect.top, screenBounds.width(), safeRect.bottom)
            }
        }
        return null
    }

    /**
     * Locates the active bottom tab reliably using two passes:
     * 1. Direct View ID lookup (zero tree exhaustion on large Explore grids).
     * 2. Bounded BFS skipping scrollable feed/grid subtrees if tab IDs changed.
     */
    private fun findBottomNavSelection(
        root: AccessibilityNodeInfo,
        screenBounds: Rect
    ): BottomNavResult {
        val density = resources.displayMetrics.density
        val minBottomRegionTop = (screenBounds.height() * 0.72f).toInt()
        val maxTabHeight = (120 * density).toInt()

        var anyVisibleTab = false
        var bestSelectedTab = BottomTab.NONE
        var minVisibleTabTop = screenBounds.height()

        // Pass 1: Direct lookup on known Instagram tab View IDs
        for ((tabId, tabType) in TAB_ID_SPECS) {
            val nodes = root.findAccessibilityNodeInfosByViewId(tabId)
            for (node in nodes) {
                try {
                    if (!node.isVisibleToUser) continue
                    val bounds = Rect()
                    node.getBoundsInScreen(bounds)
                    if (bounds.top < minBottomRegionTop || bounds.height() !in 20..maxTabHeight) {
                        continue
                    }
                    anyVisibleTab = true
                    if (bounds.top < minVisibleTabTop) {
                        minVisibleTabTop = bounds.top
                    }
                    val desc = node.contentDescription?.toString()?.lowercase() ?: ""
                    if (bestSelectedTab == BottomTab.NONE && isTabSelectedOrDescendant(node, desc)) {
                        bestSelectedTab = tabType
                    }
                } finally {
                    recycleNode(node)
                }
            }
        }

        if (anyVisibleTab && bestSelectedTab != BottomTab.NONE) {
            return BottomNavResult(bestSelectedTab, minVisibleTabTop, hasVisibleTabBar = true)
        }

        // Pass 2: Bounded BFS skipping RecyclerView / ViewPager / Grid subtrees
        val queue = ArrayDeque<Pair<AccessibilityNodeInfo, Boolean>>() // (node, shouldRecycle)
        queue.add(root to false)
        var visited = 0

        while (queue.isNotEmpty()) {
            val (node, shouldRecycle) = queue.removeFirst()
            try {
                if (visited >= MAX_NAV_BFS_NODES) continue
                visited++

                if (!node.isVisibleToUser) continue

                val bounds = Rect()
                node.getBoundsInScreen(bounds)
                if (bounds.bottom < minBottomRegionTop) continue

                val cls = node.className?.toString()?.lowercase() ?: ""
                val resId = node.viewIdResourceName?.lowercase() ?: ""
                // Never descend into scrolling feed/Explore/Reels pagers when looking for bottom tab bar
                if (node !== root && isFeedScrollContainer(cls, resId, bounds, screenBounds)) {
                    continue
                }

                if (bounds.top >= minBottomRegionTop &&
                    bounds.height() in 20..maxTabHeight &&
                    bounds.width() in 20..(screenBounds.width() * 0.45f).toInt()
                ) {
                    val desc = node.contentDescription?.toString()?.lowercase() ?: ""
                    val text = node.text?.toString()?.lowercase() ?: ""
                    val matchedType = classifyTabLabel(resId, desc, text)
                    if (matchedType != BottomTab.NONE) {
                        anyVisibleTab = true
                        if (bounds.top < minVisibleTabTop) {
                            minVisibleTabTop = bounds.top
                        }
                        if (bestSelectedTab == BottomTab.NONE && isTabSelectedOrDescendant(node, desc)) {
                            bestSelectedTab = matchedType
                        }
                    }
                }

                for (i in node.childCount - 1 downTo 0) {
                    val child = node.getChild(i) ?: continue
                    queue.add(child to true)
                }
            } finally {
                if (shouldRecycle) {
                    recycleNode(node)
                }
            }
        }

        // Drain any remaining queued nodes cleanly to avoid leaks
        while (queue.isNotEmpty()) {
            val (remaining, shouldRecycle) = queue.removeFirst()
            if (shouldRecycle) recycleNode(remaining)
        }

        return BottomNavResult(
            selectedTab = bestSelectedTab,
            tabBarTop = minVisibleTabTop,
            hasVisibleTabBar = anyVisibleTab
        )
    }

    private fun isFeedScrollContainer(
        clsLower: String,
        resIdLower: String,
        bounds: Rect,
        screenBounds: Rect
    ): Boolean {
        val isLarge = bounds.height() > (screenBounds.height() * 0.35f).toInt()
        if (!isLarge) return false
        return clsLower.contains("recyclerview") ||
            clsLower.contains("viewpager") ||
            clsLower.contains("abslistview") ||
            resIdLower.contains("explore_grid") ||
            resIdLower.contains("discovery_grid") ||
            resIdLower.contains("clips_viewer") ||
            resIdLower.contains("recycler_view")
    }

    private fun classifyTabLabel(resId: String, desc: String, text: String): BottomTab {
        return when {
            resId.endsWith(":id/clips_tab") || desc == "reels" || desc.startsWith("reels,") || text == "reels" -> {
                BottomTab.REELS
            }
            resId.endsWith(":id/search_tab") ||
                desc.contains("search and explore") ||
                desc == "explore" ||
                desc.startsWith("explore,") ||
                desc == "search" ||
                desc.startsWith("search,") -> {
                BottomTab.EXPLORE
            }
            resId.endsWith(":id/feed_tab") ||
                resId.endsWith(":id/profile_tab") ||
                resId.endsWith(":id/creation_tab") ||
                desc == "home" ||
                desc.startsWith("home,") ||
                desc == "profile" ||
                desc.startsWith("profile,") ||
                desc == "create" ||
                desc.startsWith("create,") -> {
                BottomTab.OTHER
            }
            else -> BottomTab.NONE
        }
    }

    private fun isTabSelectedOrDescendant(node: AccessibilityNodeInfo, descLower: String): Boolean {
        if (hasNodeSelectedFlag(node) || descLower.contains("selected")) return true

        val parent = node.parent
        if (parent != null) {
            try {
                if (hasNodeSelectedFlag(parent)) return true
            } finally {
                recycleNode(parent)
            }
        }

        // Check up to depth 2 descendants (Instagram often marks child tab_icon selected)
        for (i in 0 until node.childCount) {
            val child = node.getChild(i) ?: continue
            try {
                if (hasNodeSelectedFlag(child)) return true
                for (j in 0 until child.childCount) {
                    val grandChild = child.getChild(j) ?: continue
                    try {
                        if (hasNodeSelectedFlag(grandChild)) return true
                    } finally {
                        recycleNode(grandChild)
                    }
                }
            } finally {
                recycleNode(child)
            }
        }
        return false
    }

    private fun hasNodeSelectedFlag(node: AccessibilityNodeInfo): Boolean {
        if (node.isSelected || node.isChecked) return true
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val stateDesc = node.stateDescription?.toString()?.lowercase() ?: ""
            if (stateDesc.contains("selected")) return true
        }
        return false
    }

    private fun isSearchInputActive(root: AccessibilityNodeInfo): Boolean {
        for (id in SEARCH_INPUT_IDS) {
            val nodes = root.findAccessibilityNodeInfosByViewId(id)
            var active = false
            for (node in nodes) {
                try {
                    if (!node.isVisibleToUser) continue
                    val text = node.text?.toString()?.trim() ?: ""
                    // Active typing or non-hint typed search query
                    if (node.isFocused || (text.isNotEmpty() && !text.equals("Search", ignoreCase = true))) {
                        active = true
                    }
                } finally {
                    recycleNode(node)
                }
            }
            if (active) return true
        }
        return false
    }

    private fun findLargeClipsContainer(root: AccessibilityNodeInfo, safeRect: Rect): Rect? {
        var visited = 0
        val minWidth = (safeRect.width() * 0.75f).toInt()
        val minHeight = (safeRect.height() * 0.65f).toInt()

        fun dfs(node: AccessibilityNodeInfo, depth: Int): Rect? {
            if (visited >= MAX_CONTENT_SCAN_NODES || depth > MAX_SCAN_DEPTH) return null
            visited++
            if (!node.isVisibleToUser) return null

            val resId = node.viewIdResourceName?.lowercase() ?: ""
            val desc = node.contentDescription?.toString()?.lowercase() ?: ""
            if (resId.contains("story") || desc.contains("story")) {
                return null
            }

            val bounds = Rect()
            node.getBoundsInScreen(bounds)
            if (bounds.width() >= minWidth && bounds.height() >= minHeight) {
                if (REELS_RESOURCE_TOKENS.any { resId.contains(it) }) {
                    return bounds
                }
            }

            for (i in 0 until node.childCount) {
                val child = node.getChild(i) ?: continue
                try {
                    val found = dfs(child, depth + 1)
                    if (found != null) return found
                } finally {
                    recycleNode(child)
                }
            }
            return null
        }

        return dfs(root, 0)
    }

    private fun findTopSearchBarBottom(root: AccessibilityNodeInfo, safeRect: Rect): Int? {
        val searchIds = listOf(
            "com.instagram.android:id/action_bar_search_edit_text",
            "com.instagram.android:id/search_edit_text",
            "com.instagram.android:id/search_bar",
            "com.instagram.android:id/explore_action_bar"
        )
        val maxBottom = safeRect.top + (120 * resources.displayMetrics.density).toInt()
        for (id in searchIds) {
            val nodes = root.findAccessibilityNodeInfosByViewId(id)
            var foundBottom: Int? = null
            for (node in nodes) {
                try {
                    if (!node.isVisibleToUser) continue
                    val bounds = Rect()
                    node.getBoundsInScreen(bounds)
                    if (bounds.bottom > safeRect.top && bounds.bottom < maxBottom) {
                        foundBottom = maxOf(foundBottom ?: 0, bounds.bottom)
                    }
                } finally {
                    recycleNode(node)
                }
            }
            if (foundBottom != null) return foundBottom
        }
        return null
    }

    private fun hasVisibleViewId(root: AccessibilityNodeInfo, viewId: String): Boolean {
        val nodes = root.findAccessibilityNodeInfosByViewId(viewId)
        var found = false
        for (node in nodes) {
            try {
                if (!found && node.isVisibleToUser) {
                    found = true
                }
            } finally {
                recycleNode(node)
            }
        }
        return found
    }

    private fun findLargestVisibleById(root: AccessibilityNodeInfo, viewId: String): Rect? {
        val nodes = root.findAccessibilityNodeInfosByViewId(viewId)
        var bestRect: Rect? = null
        var bestArea = 0L
        for (node in nodes) {
            try {
                if (!node.isVisibleToUser) continue
                val bounds = Rect()
                node.getBoundsInScreen(bounds)
                if (bounds.width() > 0 && bounds.height() > 0) {
                    val area = bounds.width().toLong() * bounds.height().toLong()
                    if (area > bestArea) {
                        bestArea = area
                        bestRect = bounds
                    }
                }
            } finally {
                recycleNode(node)
            }
        }
        return bestRect
    }

    private fun findFirstVisibleByIds(
        root: AccessibilityNodeInfo,
        viewIds: List<String>,
        minSizePx: Int = 200
    ): Rect? {
        for (viewId in viewIds) {
            val nodes = root.findAccessibilityNodeInfosByViewId(viewId)
            var found: Rect? = null
            for (node in nodes) {
                try {
                    if (found == null && node.isVisibleToUser) {
                        val bounds = Rect()
                        node.getBoundsInScreen(bounds)
                        if (bounds.width() >= minSizePx && bounds.height() >= minSizePx) {
                            found = bounds
                        }
                    }
                } finally {
                    recycleNode(node)
                }
            }
            if (found != null) return found
        }
        return null
    }

    private fun getRealScreenBounds(): Rect {
        val metrics = resources.displayMetrics
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            try {
                val bounds = windowManager?.currentWindowMetrics?.bounds
                if (bounds != null && bounds.width() > 0 && bounds.height() > 0) {
                    return Rect(bounds)
                }
            } catch (_: Exception) {
            }
        }
        try {
            val realMetrics = DisplayMetrics()
            @Suppress("DEPRECATION")
            windowManager?.defaultDisplay?.getRealMetrics(realMetrics)
            if (realMetrics.widthPixels > 0 && realMetrics.heightPixels > 0) {
                return Rect(0, 0, realMetrics.widthPixels, realMetrics.heightPixels)
            }
        } catch (_: Exception) {
        }
        return Rect(0, 0, metrics.widthPixels, metrics.heightPixels)
    }

    private fun getSafeContentRect(screenBounds: Rect): Rect {
        val density = resources.displayMetrics.density
        var topInset = (24 * density).toInt()
        var bottomInset = (24 * density).toInt()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            try {
                val insets = windowManager?.currentWindowMetrics?.windowInsets?.getInsetsIgnoringVisibility(
                    WindowInsets.Type.systemBars() or WindowInsets.Type.displayCutout()
                )
                if (insets != null) {
                    topInset = maxOf(insets.top, topInset)
                    bottomInset = maxOf(insets.bottom, bottomInset)
                }
            } catch (_: Exception) {
            }
        } else {
            val statusId = resources.getIdentifier("status_bar_height", "dimen", "android")
            if (statusId > 0) {
                topInset = maxOf(resources.getDimensionPixelSize(statusId), topInset)
            }
            val navId = resources.getIdentifier("navigation_bar_height", "dimen", "android")
            if (navId > 0) {
                bottomInset = maxOf(resources.getDimensionPixelSize(navId), bottomInset)
            }
        }

        val safeBottom = maxOf(topInset + 200, screenBounds.height() - bottomInset)
        return Rect(0, topInset, screenBounds.width(), safeBottom)
    }

    private fun clampToSafeRect(rect: Rect, safeRect: Rect): Rect? {
        val result = Rect(rect)
        if (!result.intersect(safeRect)) return null
        if (result.width() < 150 || result.height() < 150) return null
        return result
    }

    private fun showOrUpdateOverlay(bounds: Rect, blockType: String) {
        if (!isServiceEnabled()) {
            removeOverlay()
            return
        }

        val existingBounds = currentBounds
        val existingView = overlayView
        val existingParams = currentParams

        // In-place update when only bounds changed (eliminates remove+add flicker)
        if (isOverlayShowing && existingView != null && currentBlockType == blockType) {
            if (existingBounds != null && rectsNearlyEqual(existingBounds, bounds)) {
                return
            }
            if (existingParams != null) {
                existingParams.x = bounds.left
                existingParams.y = bounds.top
                existingParams.width = bounds.width()
                existingParams.height = bounds.height()
                try {
                    windowManager?.updateViewLayout(existingView, existingParams)
                    currentBounds = Rect(bounds)
                    return
                } catch (_: Exception) {
                    // Fall through to fresh add
                }
            }
        }

        removeOverlay()

        val view = createBlockView(blockType, bounds)
        val params = buildWindowParams(bounds, useAccessibilityOverlay = true)

        try {
            windowManager?.addView(view, params)
            overlayView = view
            currentParams = params
            currentBounds = Rect(bounds)
            currentBlockType = blockType
            isOverlayShowing = true
        } catch (e: Exception) {
            Log.w(TAG, "TYPE_ACCESSIBILITY_OVERLAY failed (${e.message}), trying fallback")
            val canDraw = Build.VERSION.SDK_INT < Build.VERSION_CODES.M || Settings.canDrawOverlays(this)
            if (canDraw) {
                try {
                    val fallbackParams = buildWindowParams(bounds, useAccessibilityOverlay = false)
                    windowManager?.addView(view, fallbackParams)
                    overlayView = view
                    currentParams = fallbackParams
                    currentBounds = Rect(bounds)
                    currentBlockType = blockType
                    isOverlayShowing = true
                } catch (fallbackEx: Exception) {
                    Log.e(TAG, "Overlay fallback failed: ${fallbackEx.message}")
                }
            }
        }
    }

    private fun buildWindowParams(bounds: Rect, useAccessibilityOverlay: Boolean): WindowManager.LayoutParams {
        val overlayType = if (useAccessibilityOverlay && Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP_MR1) {
            WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        return WindowManager.LayoutParams(
            bounds.width(),
            bounds.height(),
            bounds.left,
            bounds.top,
            overlayType,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.OPAQUE
        ).apply {
            gravity = Gravity.TOP or Gravity.START
        }
    }

    @SuppressLint("ClickableViewAccessibility")
    private fun createBlockView(blockType: String, bounds: Rect): View {
        val inflater = LayoutInflater.from(this)
        val view = inflater.inflate(R.layout.overlay_block, null)
        view.isClickable = true
        view.isFocusable = false
        view.alpha = 1f
        view.setBackgroundColor(Color.BLACK)
        // Consume all swipe/fling gestures on the overlay surface so scrolling Reels underneath is impossible
        view.setOnTouchListener { _, _ -> true }

        val promptContainer = view.findViewById<LinearLayout>(R.id.overlay_prompt_container)
        val titleView = view.findViewById<TextView>(R.id.tv_block_title)
        val subtitleView = view.findViewById<TextView>(R.id.tv_block_subtitle)
        val goBackButton = view.findViewById<Button>(R.id.btn_go_back)

        promptContainer.visibility = View.VISIBLE
        val compactMode = bounds.height() < (240 * resources.displayMetrics.density).toInt()
        subtitleView.visibility = if (compactMode) View.GONE else View.VISIBLE

        when (blockType) {
            "YOUTUBE" -> {
                titleView.text = "YouTube Blocked"
                subtitleView.text = "ZenScroll closed YouTube to protect your focus."
                goBackButton.text = "Close YouTube"
                goBackButton.setOnClickListener {
                    closeTargetApp(YOUTUBE_PACKAGE)
                }
            }
            "FOR_YOU" -> {
                titleView.text = "Explore Blocked"
                subtitleView.text = "Stories and DMs stay open."
                goBackButton.text = "Close Instagram"
                goBackButton.setOnClickListener {
                    closeTargetApp(INSTAGRAM_PACKAGE)
                }
            }
            "CHAT_REEL" -> {
                titleView.text = "Chat Reel Blocked"
                subtitleView.text = "Direct messages remain open."
                goBackButton.text = "Close Instagram"
                goBackButton.setOnClickListener {
                    closeTargetApp(INSTAGRAM_PACKAGE)
                }
            }
            else -> {
                titleView.text = "Reels Blocked"
                subtitleView.text = "Take a quiet breath and step back from infinite scroll."
                goBackButton.text = "Close Instagram"
                goBackButton.setOnClickListener {
                    closeTargetApp(INSTAGRAM_PACKAGE)
                }
            }
        }

        return view
    }

    private fun closeTargetApp(packageToClose: String) {
        suppressPackage = packageToClose
        suppressUntilMs = System.currentTimeMillis() + EXIT_COOLDOWN_MS
        cancelTrailingScan()
        removeOverlay()
        resetAllAppSessions()

        // Immediately exit to the Android Home screen
        performGlobalAction(GLOBAL_ACTION_HOME)

        // Request background process cleanup after leaving foreground, and re-verify window state
        handler.postDelayed({
            try {
                val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                am.killBackgroundProcesses(packageToClose)
                if (packageToClose == YOUTUBE_PACKAGE) {
                    am.killBackgroundProcesses(YOUTUBE_MUSIC_PACKAGE)
                }
            } catch (e: Exception) {
                Log.w(TAG, "Background kill failed for $packageToClose: ${e.message}")
            }
        }, 350L)

        // If user immediately re-opens blocked app after home animation, re-enforce right after cooldown
        handler.postDelayed({
            suppressPackage = null
            val activePkg = rootInActiveWindow?.packageName?.toString()
            if (activePkg == YOUTUBE_PACKAGE || activePkg == YOUTUBE_MUSIC_PACKAGE) {
                isInYouTube = true
                handleYouTubeActive()
            } else if (activePkg == INSTAGRAM_PACKAGE) {
                isInInstagram = true
                triggerInstagramScanNow()
            }
        }, EXIT_COOLDOWN_MS + 50L)
    }

    private fun removeOverlay() {
        val view = overlayView
        if (isOverlayShowing && view != null) {
            try {
                windowManager?.removeViewImmediate(view)
            } catch (e: Exception) {
                Log.e(TAG, "Failed to remove overlay view: ${e.message}")
            }
        }
        overlayView = null
        currentParams = null
        currentBounds = null
        currentBlockType = null
        isOverlayShowing = false
    }

    private fun resetCurrentReelsViewState() {
        isInReelsFeed = false
        lastReelSignature = null
        lastPagerIndex = -1
        observedScrollEventInReels = false
        latestSettledPagerIndex = -1
    }

    private fun resetReelsCounters() {
        reelCount = 0
        lastReelIncrementTimeMs = 0L
        pendingSignatureSyncUntilMs = 0L
        lastScrollCandidateTimeMs = 0L
        latestPagerIndexTimeMs = 0L
        resetCurrentReelsViewState()
    }

    private fun resetInstagramSession() {
        isInInstagram = false
        resetReelsCounters()
    }

    private fun resetAllAppSessions() {
        isInYouTube = false
        resetInstagramSession()
    }

    private fun rectsNearlyEqual(a: Rect, b: Rect, tolerance: Int = 16): Boolean {
        return abs(a.left - b.left) <= tolerance &&
            abs(a.top - b.top) <= tolerance &&
            abs(a.right - b.right) <= tolerance &&
            abs(a.bottom - b.bottom) <= tolerance
    }

    private fun recycleNode(node: AccessibilityNodeInfo) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            @Suppress("DEPRECATION")
            node.recycle()
        }
    }

    override fun onInterrupt() {
        cancelTrailingScan()
        removeOverlay()
        resetAllAppSessions()
        Log.d(TAG, "Accessibility Service Interrupted")
    }

    override fun onDestroy() {
        cancelTrailingScan()
        handler.removeCallbacksAndMessages(null)
        watchdogScheduled = false
        prefs?.unregisterOnSharedPreferenceChangeListener(prefsListener)
        removeOverlay()
        resetAllAppSessions()
        super.onDestroy()
        Log.d(TAG, "Accessibility Service Destroyed")
    }
}
