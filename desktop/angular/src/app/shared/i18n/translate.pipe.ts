import { Pipe, PipeTransform } from '@angular/core';
import { TranslationService } from './translation.service';

/**
 * Template translation pipe.
 *
 * Usage:
 *   {{ 'settings.title' | translate }}
 *   {{ 'errors.coreNotRunning' | translate }}
 *
 * The pipe is impure so it re-evaluates when the language changes.
 */
@Pipe({ name: 'translate', pure: false })
export class TranslatePipe implements PipeTransform {
  constructor(private translation: TranslationService) {}

  transform(key: string, params?: Record<string, string>): string {
    return this.translation.t(key, params);
  }
}
