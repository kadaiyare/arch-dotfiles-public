#!/usr/bin/env python3
"""Host-session smoke test, using a temporary MPRIS service with no audio output."""
import argparse
import json
from pathlib import Path
import subprocess
import sys
import time


def fixture(folder):
    import dbus
    import dbus.service
    from dbus.mainloop.glib import DBusGMainLoop
    from gi.repository import GLib
    DBusGMainLoop(set_as_default=True)
    bus = dbus.SessionBus()
    name = dbus.service.BusName('org.mpris.MediaPlayer2.frost_shell_test', bus)
    calls = folder / 'mpris-calls.jsonl'
    art = folder / 'test-cover.svg'
    art.write_text('<svg xmlns="http://www.w3.org/2000/svg" width="400" height="400"><rect width="400" height="400" fill="#e6e9ef"/><circle cx="200" cy="200" r="146" fill="#7287fd"/><circle cx="200" cy="200" r="90" fill="#b4befe"/><circle cx="200" cy="200" r="18" fill="#eff1f5"/><path d="M40 330L360 70" stroke="#fff" stroke-width="2" opacity=".6"/></svg>')
    player_if = 'org.mpris.MediaPlayer2.Player'
    root_if = 'org.mpris.MediaPlayer2'

    class Player(dbus.service.Object):
        def __init__(self):
            super().__init__(name, '/org/mpris/MediaPlayer2')
            self.playing = True
            self.position = 78_000_000
            self.track = 1

        def metadata(self):
            return dbus.Dictionary({'mpris:trackid': dbus.ObjectPath('/frost/track' + str(self.track)),
                'mpris:length': dbus.Int64(216_000_000), 'mpris:artUrl': art.as_uri(),
                'xesam:title': 'Glass / ' + str(self.track), 'xesam:artist': dbus.Array(['Frost Test'], signature='s'),
                'xesam:album': 'Lavender Sessions'}, signature='sv')

        def props(self, interface):
            if interface == root_if:
                return {'Identity': 'Frost Test Player', 'DesktopEntry': 'firefox',
                    'CanQuit': False, 'CanRaise': False, 'HasTrackList': False,
                    'SupportedUriSchemes': dbus.Array(['file'], signature='s'),
                    'SupportedMimeTypes': dbus.Array(['audio/flac'], signature='s')}
            if interface == player_if:
                return {'PlaybackStatus': 'Playing' if self.playing else 'Paused', 'Metadata': self.metadata(),
                    'Position': dbus.Int64(self.position), 'Rate': 1.0, 'MinimumRate': 1.0, 'MaximumRate': 1.0,
                    'Volume': 0.0, 'LoopStatus': 'None', 'Shuffle': False,
                    'CanGoNext': True, 'CanGoPrevious': True, 'CanPlay': True, 'CanPause': True,
                    'CanSeek': True, 'CanControl': True}
            return {}

        @dbus.service.method('org.freedesktop.DBus.Properties', in_signature='ss', out_signature='v')
        def Get(self, interface, prop): return self.props(interface)[prop]

        @dbus.service.method('org.freedesktop.DBus.Properties', in_signature='s', out_signature='a{sv}')
        def GetAll(self, interface): return self.props(interface)

        @dbus.service.method('org.freedesktop.DBus.Properties', in_signature='ssv')
        def Set(self, interface, prop, value): pass

        @dbus.service.signal('org.freedesktop.DBus.Properties', signature='sa{sv}as')
        def PropertiesChanged(self, interface, changed, invalidated): pass

        def record(self, method):
            with calls.open('a') as f: f.write(json.dumps({'method': method}) + '\n')

        @dbus.service.method(player_if)
        def PlayPause(self):
            self.playing = not self.playing
            self.record('PlayPause')
            self.PropertiesChanged(player_if, {'PlaybackStatus': 'Playing' if self.playing else 'Paused'}, [])

        @dbus.service.method(player_if)
        def Play(self):
            self.playing = True
            self.record('Play')
            self.PropertiesChanged(player_if, {'PlaybackStatus': 'Playing'}, [])

        @dbus.service.method(player_if)
        def Pause(self):
            self.playing = False
            self.record('Pause')
            self.PropertiesChanged(player_if, {'PlaybackStatus': 'Paused'}, [])

        @dbus.service.method(player_if)
        def Next(self):
            self.track += 1
            self.record('Next')
            self.PropertiesChanged(player_if, {'Metadata': self.metadata()}, [])

        @dbus.service.method(player_if)
        def Previous(self):
            self.track = max(1, self.track - 1)
            self.record('Previous')
            self.PropertiesChanged(player_if, {'Metadata': self.metadata()}, [])

        @dbus.service.method(player_if, in_signature='ox')
        def SetPosition(self, track, position):
            self.position = position
            self.record('SetPosition')

    obj = Player()
    (folder / 'fixture-ready').write_text('ready')
    GLib.MainLoop().run()


def main(folder):
    folder.mkdir(parents=True, exist_ok=True)
    prefix = ['qs', '-p', str(Path.home() / '.config/quickshell/nucleus-shell'), 'ipc', 'call']
    def ipc(target, method, *args):
        return subprocess.check_output(prefix + [target, method] + list(args), text=True, timeout=8).strip()
    def state(): return json.loads(ipc('glassShell', 'status'))
    monitors = json.loads(subprocess.check_output(['hyprctl', 'monitors', '-j'], text=True))
    monitor = next((m for m in monitors if m.get('focused')), monitors[0])
    screen = monitor['name']
    target = 'glassIsland-' + screen
    def geometry(): return json.loads(ipc(target, 'status'))
    def key(name):
        for direction in ['down', 'up']:
            subprocess.run(['hyprctl', 'dispatch', f'hl.dsp.send_key_state({{mods="",key="{name}",state="{direction}"}})'], check=True, stdout=subprocess.DEVNULL)
        time.sleep(.06)
    def shot(name): subprocess.run(['grim', '-o', screen, str(folder / name)], check=True)
    def wait_for(test):
        end = time.monotonic() + 8
        while time.monotonic() < end:
            if test(): return
            time.sleep(.1)
        raise AssertionError('Timed out waiting for shell state')
    checks = []
    initial = state()
    player = None
    try:
        ipc('glassShell', 'hide')
        if state()['left']: ipc('sidebarLeft', 'toggle')
        if state()['right']: ipc('sidebarRight', 'toggle')
        time.sleep(.5)
        compact = geometry()
        ipc('glassShell', 'open', 'calendar', screen)
        time.sleep(.55)
        calendar = geometry()
        assert calendar['progress'] == 1 and calendar['rect']['height'] > 350
        assert calendar['rect']['height'] > compact['rect']['height'] * 6
        shot('calendar-verified.png')
        key('Escape')
        assert state()['mode'] == 'compact'
        checks.append('The same central surface expands to a calendar and closes with Escape')
        for side in ['Left', 'Right']:
            ipc('sidebar' + side, 'toggle')
            wait_for(lambda: state()[side.lower() + 'Progress'] == 1)
            assert state()[side.lower() + 'Progress'] == 1
            key('Escape')
            time.sleep(.4)
            assert state()[side.lower() + 'Progress'] == 0
        checks.append('Both detached drawers open fully and close with Escape')
        for _ in range(6):
            ipc('glassShell', 'open', 'calendar', screen)
            time.sleep(.035)
            ipc('glassShell', 'hide')
            time.sleep(.035)
        time.sleep(.4)
        assert geometry()['progress'] == 0
        checks.append('Interrupted morphs return to the compact geometry')
        subprocess.run(['notify-send', '--app-name=Frost Shell Test', '--expire-time=1600', '通知テスト', '時計と同じガラス面を使います'], check=True)
        wait_for(lambda: json.loads(ipc('glassGadget', 'status'))['peeking'])
        time.sleep(.5)
        shot('notification-verified.png')
        wait_for(lambda: not json.loads(ipc('glassGadget', 'status'))['peeking'])
        checks.append('Real desktop notification peeks the handset and retracts after expiry')
        player = subprocess.Popen([sys.executable, __file__, '--fixture', str(folder)], stdout=subprocess.DEVNULL, stderr=(folder / 'fixture.log').open('w'))
        wait_for(lambda: (folder / 'fixture-ready').exists())
        wait_for(lambda: 'frost_shell_test' in subprocess.check_output(['playerctl', '-l'], text=True))
        ipc('glassShell', 'open', 'media', screen)
        time.sleep(.8)
        media = geometry()
        assert media['cover']['visible'] and media['cover']['width'] > 190
        shot('media-verified.png')
        for _ in range(16):
            if geometry()['focus'] == 'glass-pause': break
            key('Tab')
        assert geometry()['focus'] == 'glass-pause', geometry()
        key('space')
        calls = folder / 'mpris-calls.jsonl'
        wait_for(lambda: calls.exists() and 'Pause' in calls.read_text())
        assert subprocess.check_output(['playerctl', '-p', 'frost_shell_test', 'status'], text=True).strip() == 'Paused'
        checks.append('Artwork moves into the player and keyboard playback controls reach a real MPRIS service')
        ipc('audioMixer', 'open', screen)
        time.sleep(.4)
        assert state()['mode'] == 'compact'
        ipc('audioMixer', 'hide')
        checks.append('Opening the mixer dismisses the central surface')
        report = {'passed': True, 'checks': checks, 'compact': compact, 'calendar': calendar, 'media': media}
        (folder / 'glass-shell-smoke.json').write_text(json.dumps(report, indent=2, ensure_ascii=False))
        print(json.dumps(report, ensure_ascii=False))
    finally:
        if player:
            player.terminate()
            player.wait(timeout=5)
        ipc('audioMixer', 'hide')
        ipc('glassShell', 'hide')
        if state()['left']: ipc('sidebarLeft', 'toggle')
        if state()['right']: ipc('sidebarRight', 'toggle')
        if initial['left']: ipc('sidebarLeft', 'toggle')
        if initial['right']: ipc('sidebarRight', 'toggle')
        if initial['mode'] in ['calendar', 'media']: ipc('glassShell', 'open', initial['mode'], initial['screen'])


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--fixture', type=Path)
    parser.add_argument('--artifacts', type=Path)
    args = parser.parse_args()
    if args.fixture: fixture(args.fixture)
    elif args.artifacts: main(args.artifacts)
    else: parser.error('--artifacts is required')
