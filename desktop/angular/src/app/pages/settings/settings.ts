import { Component, OnDestroy, OnInit } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { ConfigService, Setting } from '@safing/portmaster-api';
import { Subscription } from 'rxjs';
import { StatusService, VersionStatus } from 'src/app/services';
import { ActionIndicatorService } from 'src/app/shared/action-indicator';
import { fadeInAnimation } from 'src/app/shared/animations';
import { SaveSettingEvent } from 'src/app/shared/config/generic-setting/generic-setting';
import { TranslationService } from 'src/app/shared/i18n';

@Component({
  templateUrl: './settings.html',
  styleUrls: [
    '../page.scss',
    './settings.scss'
  ],
  animations: [fadeInAnimation]
})
export class SettingsComponent implements OnInit, OnDestroy {
  /** @private The current search term for the settings. */
  searchTerm: string = '';

  /** @private All settings currently displayed. */
  settings: Setting[] = [];

  /** @private The available and selected resource versions. */
  versions: VersionStatus | null = null;

  /**
   * @private
   * The key of the setting to highligh, if any ...
   */
  highlightSettingKey: string | null = null;

  /** @private Currently selected language code (e.g. 'en' or 'pl'). */
  lang: string = '';

  /** @private Languages offered in the settings selector. */
  langs: { code: string; name: string }[] = [];

  /** Subscription to watch all available settings. */
  private subscription = Subscription.EMPTY;

  constructor(
    public configService: ConfigService,
    public statusService: StatusService,
    private actionIndicator: ActionIndicatorService,
    private route: ActivatedRoute,
    public translation: TranslationService,
  ) { }

  ngOnInit(): void {
    this.subscription = new Subscription();

    this.lang = this.translation.getLang();
    this.langs = this.translation.getSupportedLangs().map((code) => ({
      code,
      name: code === 'pl' ? 'Polski' : 'English'
    }));

    this.loadSettings();

    // Request the current resource versions once. We add
    // it to the subscription to prevent a memory leak in
    // case the user leaves the page before the versions
    // have been loaded.
    const versionSub = this.statusService.getVersions()
      .subscribe(version => this.versions = version);

    this.subscription.add(versionSub);

    const querySub = this.route.queryParamMap
      .subscribe(
        params => {
          this.highlightSettingKey = params.get('setting');
        }
      )
    this.subscription.add(querySub);
  }

  ngOnDestroy() {
    this.subscription.unsubscribe();
  }

  /**
   * Loads all settings from the portmaster.
   */
  private loadSettings() {
    const configSub = this.configService.query('')
      .subscribe(settings => this.settings = settings);
    this.subscription.add(configSub);
  }

  /**
   * @private
   * SaveSettingEvent is emitted by the settings-view
   * component when a value has been changed and should be saved.
   *
   * @param event The save-settings event
   */
  /**
   * Called when the user picks a different language in the settings.
   * Switches the translation immediately and persists the choice.
   */
  onLangChange(): void {
    this.translation.setLang(this.lang).catch((err) => {
      console.error('Failed to change language', err);
      this.actionIndicator.error('Failed to change language', err);
    });
  }

  saveSetting(event: SaveSettingEvent) {
    let idx = this.settings.findIndex(setting => setting.Key === event.key);
    if (idx < 0) {
      return;
    }

    const setting = {
      ...this.settings[idx],
    }

    if (event.isDefault) {
      delete (setting['Value']);
    } else {
      setting.Value = event.value;
    }

    this.configService.save(setting)
      .subscribe({
        next: () => {
          if (!!event.accepted) {
            event.accepted();
          }

          this.settings[idx] = setting;

          // copy the settings into a new array so we trigger
          // an input update due to changed array identity.
          this.settings = [...this.settings];

          // for the release level setting we need to
          // to a page-reload since portmaster will now
          // return more settings.
          if (setting.Key === 'core/releaseLevel') {
            this.loadSettings();
          }
        },
        error: err => {
          if (!!event.rejected) {
            event.rejected(err);
          }

          this.actionIndicator.error('Failed to save setting', err);
          console.error(err);
        }
      })
  }
}
