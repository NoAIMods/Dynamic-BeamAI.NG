/**
 * Dynamic BeamAI.NG - Cognition Monitor
 * Version 0.1.0-early-access (Early Access)
 * Copyright (c) 2026 NoAIMods
 *
 * Real-time dashboard for the human-authored driver behavior engine.
 *
 * The monitor receives telemetry over two independent channels. The
 * authoritative channel is the DynamicBeamAINGTelemetry guihook, which the
 * GE extension pushes every 0.25 s. The secondary channel polls
 * getTelemetry() on every streamsUpdate so the dashboard remains current
 * between pushes. Previously the app relied on the hook alone, which left
 * the stat tiles a full push interval behind a persona change; dual-channel
 * delivery removes that latency and cannot render a stale frame, because the
 * newest payload always wins regardless of which channel delivered it.
 */
'use strict';

angular.module('beamng.apps')
.directive('dynamicBeamAingCognitionMonitor', ['$timeout', function ($timeout) {
  return {
    templateUrl: '/ui/modules/apps/DynamicBeamAINGCognitionMonitor/app.html',
    replace: true,
    restrict: 'EA',
    scope: true,
    link: function (scope, element, attrs) {

      /**
       * Telemetry schema mirrored from the GE extension. Defaults are
       * populated up front so the template never binds against undefined
       * during the first frame. Human Confidence defaults to 1 because the
       * engine is human-authored by construction; the value is reported, not
       * estimated.
       */
      scope.telemetry = {
        version: '0.1.0-early-access',
        earlyAccess: true,
        enabled: true,
        activePersonas: 0,
        managedVehicles: 0,
        meanIntentHorizon: 0,
        yieldWindow: 0,
        humanConfidence: 1,
        volumetricDensity: 0,
        cognitionBudgetMs: 0,
        budgetUsedMs: 0,
        personaMix: [],
        intentStream: [],
        flags: {
          adaptiveCognition: true,
          sharedWorkBudgets: true,
          intentSmoothing: true,
          laneSemantics: true,
          volumetricIntelligence: true
        }
      };

      /**
       * Flag metadata drives the toggle list. Keeping labels and
       * descriptions here, rather than in the template, gives the engine a
       * single authoritative definition of each flag that the UI cannot
       * drift away from.
       */
      scope.flagDefinitions = [
        { key: 'adaptiveCognition', label: 'Adaptive Cognition', description: 'Scales persona reasoning depth with traffic density.' },
        { key: 'sharedWorkBudgets', label: 'Shared Work Budgets', description: 'Distributes cognition time evenly across the fleet.' },
        { key: 'intentSmoothing', label: 'Intent Smoothing', description: 'Filters intent transitions for natural driver behavior.' },
        { key: 'laneSemantics', label: 'Lane Semantics', description: 'Resolves lane meaning from road context.' },
        { key: 'volumetricIntelligence', label: 'Volumetric Intelligence', description: 'Reasons inside a spherical intelligence volume around each driver.' }
      ];

      scope.lastUpdate = 0;
      scope.isLive = false;

      var liveTimeout = null;
      var pollInFlight = false;

      /**
       * Applies a telemetry payload to scope. Both delivery channels funnel
       * through this one function, so the merge rules are identical no matter
       * where a frame came from. Missing fields keep their previous value
       * instead of resetting; a partial payload therefore cannot blank a tile.
       */
      function applyTelemetry (data) {
        if (!data || typeof data !== 'object') return;

        Object.keys(data).forEach(function (key) {
          if (data[key] !== undefined && data[key] !== null) {
            scope.telemetry[key] = data[key];
          }
        });

        // Lua serializes empty tables as objects; normalize so ng-repeat
        // receives an array in every case.
        if (!Array.isArray(scope.telemetry.personaMix)) {
          scope.telemetry.personaMix = Object.keys(scope.telemetry.personaMix || {}).map(function (k) {
            return scope.telemetry.personaMix[k];
          });
        }
        if (!Array.isArray(scope.telemetry.intentStream)) {
          scope.telemetry.intentStream = Object.keys(scope.telemetry.intentStream || {}).map(function (k) {
            return scope.telemetry.intentStream[k];
          });
        }

        scope.lastUpdate = Date.now();
        scope.isLive = true;

        // The Live indicator decays after 1.5 s without telemetry, six push
        // intervals, so a single dropped frame cannot flicker the dot.
        if (liveTimeout) $timeout.cancel(liveTimeout);
        liveTimeout = $timeout(function () { scope.isLive = false; }, 1500);
      }

      /**
       * Authoritative channel: the guihook pushed by the GE extension every
       * 0.25 s. $evalAsync schedules the digest without forcing one, which
       * is the documented pattern for hooks arriving outside Angular.
       */
      scope.$on('DynamicBeamAINGTelemetry', function (event, data) {
        scope.$evalAsync(function () { applyTelemetry(data); });
      });

      /**
       * Subscribing to electrics ticks the app with the physics step. The
       * electrics stream is published by every vehicle on every frame, which
       * makes streamsUpdate the most reliable clock available to a UI app;
       * the poll below rides that clock instead of maintaining its own timer.
       */
      StreamsManager.add(['electrics']);

      /**
       * Secondary channel: polls getTelemetry() on every streamsUpdate. The
       * in-flight guard keeps at most one engineLua request outstanding, so
       * the poll cannot queue work faster than the GE VM resolves it.
       */
      scope.$on('streamsUpdate', function (event, streams) {
        if (pollInFlight) return;
        pollInFlight = true;
        bngApi.engineLua('extensions.dynamicBeamAING and extensions.dynamicBeamAING.getTelemetry()', function (data) {
          pollInFlight = false;
          scope.$evalAsync(function () { applyTelemetry(data); });
        });
      });

      /**
       * Toggles a behavior flag. The UI updates optimistically and the next
       * telemetry frame confirms the engine-side value, so the switch responds
       * immediately while the engine remains the source of truth.
       */
      scope.toggleFlag = function (key) {
        var next = !scope.telemetry.flags[key];
        scope.telemetry.flags[key] = next;
        bngApi.engineLua('extensions.dynamicBeamAING.setFlag("' + key + '", ' + (next ? 'true' : 'false') + ')');
      };

      scope.percent = function (value) {
        return Math.round((value || 0) * 100);
      };

      scope.budgetPercent = function () {
        var t = scope.telemetry;
        if (!t.cognitionBudgetMs) return 0;
        return Math.min(100, Math.round((t.budgetUsedMs / t.cognitionBudgetMs) * 100));
      };

      scope.formatSeconds = function (value) {
        return (value || 0).toFixed(2) + ' s';
      };

      scope.formatTime = function (t) {
        var total = Math.floor(t || 0);
        var m = Math.floor(total / 60);
        var s = total % 60;
        return (m < 10 ? '0' : '') + m + ':' + (s < 10 ? '0' : '') + s;
      };

      /**
       * Releases the electrics subscription and the live timer. StreamsManager
       * reference-counts subscriptions, so removal cannot affect another app
       * that subscribed to the same stream.
       */
      scope.$on('$destroy', function () {
        StreamsManager.remove(['electrics']);
        if (liveTimeout) $timeout.cancel(liveTimeout);
      });
    }
  };
}]);
