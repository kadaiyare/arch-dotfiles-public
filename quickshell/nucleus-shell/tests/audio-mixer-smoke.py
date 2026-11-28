#!/usr/bin/env python3
"""Exercise the real mixer with silent, temporary PipeWire streams/devices."""
import argparse
import json
import os
from pathlib import Path
import subprocess
import tempfile
import time
import wave


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--config', type=Path, default=Path.home()/'.config/quickshell/nucleus-shell')
    parser.add_argument('--report', type=Path, required=True)
    parser.add_argument('--screenshot', type=Path)
    args = parser.parse_args()
    prefix = ['qs', '-p', str(args.config), 'ipc', 'call', 'audioMixer']
    def ipc(method, *values):
        return subprocess.check_output(prefix+[method]+[str(v) for v in values], text=True, timeout=10).strip()
    def state():return json.loads(ipc('status'))
    def wait_for(test, message):
        end = time.monotonic()+10
        while time.monotonic()<end:
            value = state()
            if test(value):return value
            time.sleep(.1)
        raise AssertionError(message)
    def native_volume(node):
        value = subprocess.check_output(['wpctl', 'get-volume', str(node)], text=True, timeout=5)
        return float(value.split()[1]), '[MUTED]' in value
    checks = []
    processes = []
    output_id = None
    output_name = 'frost-mixer-test-output-'+str(os.getpid())
    initial = state()
    original_output = initial['output']
    if original_output < 0:raise RuntimeError('A real output is needed for this smoke test')
    monitors = json.loads(subprocess.check_output(['hyprctl', 'monitors', '-j'], text=True))
    screen = next((m['name'] for m in monitors if m.get('focused')), monitors[0]['name'])
    first = 'io.github.frost.mixer-test-a'
    second = 'io.github.frost.mixer-test-b'
    try:
        ipc('open', screen)
        with tempfile.TemporaryDirectory(prefix='frost-mixer-silence-') as folder:
            audio = Path(folder)/'silence.wav'
            with wave.open(str(audio), 'wb') as file:
                file.setnchannels(2);file.setsampwidth(2);file.setframerate(48000)
                file.writeframes(bytes(48000*4*60))
            for key, name in [(first, 'Frost Mixer Test A'), (first, 'Frost Mixer Test A'), (second, 'Frost Mixer Test B')]:
                properties = {'application.id':key,'application.name':name,
                              'application.icon-name':'multimedia-volume-control','media.name':'無音の動作確認'}
                processes.append(subprocess.Popen(['pw-play', '--properties', json.dumps(properties), str(audio)],
                                                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL))
            current = wait_for(lambda s: any(a['key']==first and len(a['nodes'])==2 for a in s['apps']) and
                               any(a['key']==second for a in s['apps']), 'Silent streams did not appear/group')
            group_a = next(a for a in current['apps'] if a['key']==first)
            group_b = next(a for a in current['apps'] if a['key']==second)
            checks.append('Three real playback streams grouped into two apps')
            untouched = {node:native_volume(node) for node in group_b['nodes']}
            ipc('setAppVolume', first, 37)
            wait_for(lambda s: any(a['key']==first and abs(a['volume']-.37)<.005 for a in s['apps']), 'Volume did not update')
            assert all(abs(native_volume(node)[0]-.37)<.015 for node in group_a['nodes'])
            assert all(native_volume(node)==value for node,value in untouched.items())
            checks.append('App volume updates every grouped stream and leaves other apps unchanged')
            ipc('toggleAppMute', first)
            wait_for(lambda s: any(a['key']==first and a['muted'] for a in s['apps']), 'Mute did not update')
            assert all(native_volume(node)[1] for node in group_a['nodes'])
            ipc('toggleAppMute', first)
            wait_for(lambda s: any(a['key']==first and not a['muted'] for a in s['apps']), 'Unmute did not update')
            checks.append('Per-app mute/unmute reaches PipeWire')
            for percent, expected in [(140,1.0),(-20,0.0),(37,.37)]:
                ipc('setAppVolume', first, percent)
                wait_for(lambda s:any(a['key']==first and abs(a['volume']-expected)<.005 for a in s['apps']), 'Volume clamp failed')
            checks.append('App volume is limited to 0–100%')
            if args.screenshot:
                args.screenshot.parent.mkdir(parents=True, exist_ok=True)
                subprocess.run(['grim','-o',screen,str(args.screenshot)],check=True)
            properties = {'factory.name':'support.null-audio-sink','node.name':output_name,
                          'node.description':'Mixer temporary silent output','media.class':'Audio/Sink',
                          'audio.position':['FL','FR'],'object.linger':True,'node.virtual':True,'priority.session':0}
            subprocess.run(['pw-cli','create-node','adapter',json.dumps(properties)],check=True,
                           capture_output=True,text=True,timeout=10)
            current = wait_for(lambda s:any(o['name']=='Mixer temporary silent output' for o in s['outputs']), 'Output hotplug did not appear')
            output_id = next(o['id'] for o in current['outputs'] if o['name']=='Mixer temporary silent output')
            ipc('selectOutput', output_id)
            wait_for(lambda s:s['output']==output_id, 'Default output did not change')
            ipc('selectOutput', original_output)
            wait_for(lambda s:s['output']==original_output, 'Original output did not restore')
            checks.append('Output hotplug, device selection and restoration work')
            subprocess.run(['pw-cli','destroy',str(output_id)],check=True,capture_output=True,timeout=5)
            output_id = None
            wait_for(lambda s:all(o['name']!='Mixer temporary silent output' for o in s['outputs']), 'Unplugged output remained visible')
            checks.append('Removed devices disappear cleanly')
            for process in processes:process.terminate()
            for process in processes:process.wait(timeout=5)
            wait_for(lambda s:all(a['key'] not in (first,second) for a in s['apps']), 'Ended apps remained visible')
            checks.append('Ended playback is removed from the app list')
    finally:
        for process in processes:
            if process.poll() is None:
                process.terminate()
                try:process.wait(timeout=5)
                except subprocess.TimeoutExpired:process.kill();process.wait()
        # Use wpctl directly as a fallback, even if the shell failed mid-test.
        subprocess.run(['wpctl','set-default',str(original_output)],capture_output=True,timeout=5)
        if output_id is not None:
            subprocess.run(['pw-cli','destroy',str(output_id)],capture_output=True,timeout=5)
        else:
            dump=json.loads(subprocess.check_output(['pw-dump'],text=True,timeout=5))
            for node in dump:
                if node.get('info',{}).get('props',{}).get('node.name')==output_name:
                    subprocess.run(['pw-cli','destroy',str(node['id'])],capture_output=True,timeout=5)
        ipc('hide')
    final = wait_for(lambda s:not s['open'] and s.get('views',0)==0, 'Mixer did not release its view after closing')
    assert final['output']==original_output and not final['open']
    report = {'passed':True,'checks':checks,'original_output_restored':original_output,'final_state':final}
    args.report.parent.mkdir(parents=True,exist_ok=True)
    args.report.write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
    print(json.dumps(report,ensure_ascii=False))


if __name__=='__main__':main()
