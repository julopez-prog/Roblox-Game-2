"""Build a local Studio-only, single-session acceptance reel from the playable place."""
from pathlib import Path
import subprocess,sys,xml.etree.ElementTree as ET,shutil,tempfile
here=Path(__file__).resolve().parent
base=here.parent
place=base/'BARBREAK-Encore.rbxlx'
dest=Path(sys.argv[1]) if len(sys.argv)>1 else base/'BARBREAK-Encore-Studio-Tour.rbxlx'
assert dest.resolve()!=place.resolve() and dest.suffix=='.rbxlx'
xml=place.read_text('utf8')
def snippet(name):
    return (here/(name+'.luau')).read_text('utf-8-sig')
server=snippet('StageTour')
server='''
if game:GetService("RunService"):IsStudio() then
    local ready=Instance.new("RemoteEvent")
    ready.Name="StartReel"
    local sent=false
    ready.OnServerEvent:Connect(function(player)
        if sent or #game.Players:GetPlayers()~=1 then return end
        sent=true
        task.wait(1)
'''+server+'''
        ready:FireClient(player)
    end)
    ready.Parent=shared
end
'''
client='''
if game:GetService("RunService"):IsStudio() then
    local p=game.Players.LocalPlayer
    local ch=p.Character or p.CharacterAdded:Wait()
    ch:WaitForChild("HumanoidRootPart")
    local ready=shared:WaitForChild("StartReel",25)
    assert(ready,"Tour driver missing")
    task.wait(1)
    local verdict=(function()
'''+snippet('TourVerdict')+'''
    end)()
'''+snippet("Listen")+'''
end
'''
for folder,ending,addition in [('server','server',server),('client','client',client)]:
    src=(base/'src'/folder/('Main.'+ending+'.luau')).read_text('utf-8-sig').strip()
    assert xml.count(src)==1
    source=src+'\n'+addition
    if shutil.which('luau-compile'):
        with tempfile.TemporaryDirectory() as tmp:
            path=Path(tmp)/'Tour.luau'
            path.write_bytes(source.encode('utf8'))
            subprocess.run(['luau-compile','--null',path],check=True)
    xml=xml.replace(src,source)
doc=ET.fromstring(xml)
assert len(list(doc.iter('ProtectedString')))>=28
dest.write_bytes(xml.encode('utf8'))
print(dest.name,"ready for a one-player Studio Play session")
