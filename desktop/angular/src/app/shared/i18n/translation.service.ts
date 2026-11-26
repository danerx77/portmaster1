import { Injectable, Optional, Inject, PLATFORM_ID } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { isPlatformBrowser } from '@angular/common';
import { invoke } from '@tauri-apps/api/core';

/**
 * Shape of a translation file: nested object of string keys.
 */
export interface TranslationStrings {
  [key: string]: TranslationStrings | string;
}

/**
 * Default (English) strings embedded as a fallback. They mirror locales/en.json
 * so the application works even when no external locale files are present.
 */
const FALLBACK_STRINGS: TranslationStrings = {
  app: {
    name: 'Portmaster',
    tagline: 'Easy Privacy',
    loading: 'Loading...',
    offline: 'Portmaster Core is not running',
    reconnect: 'Reconnecting...'
  },
  common: {
    yes: 'Yes',
    no: 'No',
    save: 'Save',
    cancel: 'Cancel',
    close: 'Close',
    apply: 'Apply',
    reset: 'Reset',
    default: 'Default',
    search: 'Search',
    filter: 'Filter',
    clear: 'Clear',
    help: 'Help',
    more: 'More',
    less: 'Less',
    language: 'Language',
    english: 'English',
    polish: 'Polish',
    connected: 'Connected',
    disconnected: 'Disconnected',
    unknown: 'Unknown',
    enabled: 'Enabled',
    disabled: 'Disabled',
    allow: 'Allow',
    block: 'Block',
    delete: 'Delete',
    edit: 'Edit',
    add: 'Add',
    remove: 'Remove',
    refresh: 'Refresh',
    back: 'Back',
    next: 'Next',
    finish: 'Finish',
    skip: 'Skip'
  },
  navigation: {
    dashboard: 'Dashboard',
    monitor: 'Monitor',
    settings: 'Settings',
    spn: 'SPN',
    support: 'Support',
    logout: 'Log out',
    expertise: 'Expertise level',
    lock: 'Lock settings',
    unlock: 'Unlock settings'
  },
  settings: {
    title: 'Global Settings',
    searchPlaceholder: 'Search settings',
    releaseLevel: 'Release level',
    locale: 'Language',
    localeDescription:
      'Choose the application language. Translation files are read from the locales folder next to the program.',
    startup: 'Start on boot',
    notifications: 'Notifications',
    prompts: 'Connection prompts',
    dns: 'Secure DNS',
    dnsProvider: 'DNS provider',
    privacyFilter: 'Privacy filter',
    bandwidth: 'Bandwidth visibility',
    networkHistory: 'Network history',
    spnSettings: 'SPN settings',
    about: 'About Portmaster',
    checkUpdates: 'Check for updates',
    version: 'Version',
    resetSettings: 'Reset all settings',
    export: 'Export settings',
    import: 'Import settings',
    saved: 'Settings saved',
    saveError: 'Failed to save settings'
  },
  dashboard: {
    title: 'Dashboard',
    connections: 'Connections',
    blocked: 'Blocked',
    allowed: 'Allowed',
    trackers: 'Trackers blocked',
    bandwidth: 'Bandwidth',
    apps: 'Applications',
    noApps: 'No applications',
    recentActivity: 'Recent activity',
    featureCard: 'Feature card'
  },
  monitor: {
    title: 'Network Monitor',
    connections: 'Active connections',
    process: 'Process',
    domain: 'Domain',
    ip: 'IP address',
    port: 'Port',
    country: 'Country',
    scope: 'Scope',
    status: 'Status',
    bytesSent: 'Sent',
    bytesReceived: 'Received',
    duration: 'Duration',
    time: 'Time',
    noConnections: 'No active connections',
    blockConnection: 'Block connection',
    allowConnection: 'Allow connection'
  },
  appView: {
    title: 'Application',
    overview: 'Overview',
    rules: 'Rules',
    connections: 'Connections',
    history: 'History',
    profile: 'Profile',
    blockAll: 'Block all',
    allowAll: 'Allow all',
    applyTo: 'Apply to',
    inbound: 'Inbound',
    outbound: 'Outbound',
    lan: 'LAN',
    internet: 'Internet',
    p2p: 'P2P',
    localhost: 'Localhost',
    noProfile: 'No profile assigned',
    fingerprint: 'Fingerprint'
  },
  spn: {
    title: 'SPN - Safing Privacy Network',
    connect: 'Connect',
    disconnect: 'Disconnect',
    status: 'Status',
    connected: 'Connected',
    disconnected: 'Disconnected',
    connecting: 'Connecting...',
    exitNode: 'Exit node',
    country: 'Country',
    region: 'Region',
    latency: 'Latency',
    noNodes: 'No nodes available',
    selectExit: 'Select exit node',
    map: 'Map',
    nodes: 'Nodes',
    routing: 'Routing',
    exclusions: 'Exclusions',
    excludeApp: 'Exclude application',
    excludeDomain: 'Exclude domain'
  },
  intro: {
    welcome: 'Welcome to Portmaster',
    step1: 'Step 1: Welcome',
    step2: 'Step 2: Trackers',
    step3: 'Step 3: DNS',
    step4: 'Step 4: Tips',
    trackers: 'Block trackers and malware',
    dns: 'Secure DNS (DoH/DoT)',
    tipups: 'Tips and hints',
    finish: 'Start using Portmaster'
  },
  errors: {
    coreNotRunning: 'Portmaster Core is not running. Please start the service.',
    connectionLost: 'Connection to Portmaster Core lost.',
    notFound: 'Not found',
    unauthorized: 'Unauthorized',
    serverError: 'Internal server error',
    tryAgain: 'Try again'
  }
};

const DEFAULT_LANG = 'en';
const SUPPORTED_LANGS = ['en', 'pl'];
const STORAGE_KEY = 'portmaster-lang';
const EXTERNAL_LOCALES_DIR = 'locales'; // folder read from disk next to the binary
const BUNDLED_LOCALES_PATH = 'assets/i18n'; // fallback bundled with the app

@Injectable({ providedIn: 'root' })
export class TranslationService {
  private strings: TranslationStrings = {};
  private lang: string = DEFAULT_LANG;
  private ready = Promise.resolve();

  constructor(
    private http: HttpClient,
    @Optional() @Inject(PLATFORM_ID) private platformId: Object
  ) {
    // Remember the chosen language across sessions (browser / dev mode).
    if (isPlatformBrowser(this.platformId)) {
      try {
        const stored = localStorage.getItem(STORAGE_KEY);
        if (stored && SUPPORTED_LANGS.includes(stored)) {
          this.lang = stored;
        }
      } catch {
        // localStorage unavailable -> keep default language.
      }
    }
  }

  /**
   * Initializes the service: loads the strings for the current language.
   * Should be called once during application bootstrap (APP_INITIALIZER).
   */
  async initialize(): Promise<void> {
    this.ready = this.loadStrings(this.lang);
    await this.ready;
  }

  /** Returns the currently active language code (e.g. 'en' or 'pl'). */
  getLang(): string {
    return this.lang;
  }

  /** Returns the list of supported language codes. */
  getSupportedLangs(): string[] {
    return [...SUPPORTED_LANGS];
  }

  /**
   * Switches the application language, reloads the strings and persists
   * the choice. Returns a promise that resolves once the new strings
   * have been loaded.
   */
  async setLang(lang: string): Promise<void> {
    if (!SUPPORTED_LANGS.includes(lang)) {
      console.warn(`[TranslationService] unsupported language: ${lang}`);
      return;
    }
    this.lang = lang;
    if (isPlatformBrowser(this.platformId)) {
      try {
        localStorage.setItem(STORAGE_KEY, lang);
      } catch {
        /* ignore */
      }
    }
    await this.loadStrings(lang);
  }

  /**
   * Translates a dot-separated key into the current language, e.g.
   * `this.t('settings.title')`. Missing keys fall back to English and,
   * ultimately, to the key itself. Supports simple {{param}} replacement.
   */
  t(key: string, params?: Record<string, string>): string {
    const value = this.lookup(this.strings, key) ?? this.lookup(FALLBACK_STRINGS, key) ?? key;
    return this.replaceParams(value, params);
  }

  private async loadStrings(lang: string): Promise<void> {
    let loaded: TranslationStrings | null = null;

    // 1. Try the external locales folder next to the executable via Tauri.
    //    This works after the program is built: drop a new locales/pl.json
    //    next to portmaster.exe and translations change without rebuilding.
    try {
      const raw: string = await invoke('read_locale_file', { lang });
      const parsed = JSON.parse(raw);
      if (parsed && typeof parsed === 'object') {
        loaded = parsed as TranslationStrings;
      }
    } catch {
      // Tauri command unavailable (not running under Tauri) or file missing.
    }

    // 2. Try the bundled copy shipped inside the app package (assets/i18n).
    if (!loaded && isPlatformBrowser(this.platformId)) {
      try {
        const raw: string = await this.http
          .get(`${BUNDLED_LOCALES_PATH}/${lang}.json`, { responseType: 'text' })
          .toPromise();
        const parsed = JSON.parse(raw);
        if (parsed && typeof parsed === 'object') {
          loaded = parsed as TranslationStrings;
        }
      } catch {
        // Bundled file missing -> fall through to embedded defaults.
      }
    }

    this.strings = loaded ?? ({} as TranslationStrings);
    console.log(`[TranslationService] language '${lang}' loaded`);
  }

  private lookup(obj: TranslationStrings, key: string): string | undefined {
    const parts = key.split('.');
    let cur: any = obj;
    for (const part of parts) {
      if (cur === null || cur === undefined || typeof cur !== 'object') {
        return undefined;
      }
      cur = cur[part];
    }
    return typeof cur === 'string' ? cur : undefined;
  }

  private replaceParams(value: string, params?: Record<string, string>): string {
    if (!params) {
      return value;
    }
    return value.replace(/\{\{(\w+)\}\}/g, (_match, name) => {
      return params[name] !== undefined ? params[name] : `{{${name}}}`;
    });
  }
}
