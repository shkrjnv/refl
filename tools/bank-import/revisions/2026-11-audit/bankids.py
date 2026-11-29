import json,glob
from collections import defaultdict
def bank():
    """(item id) -> (path, topic index, task index, task dict, data)"""
    out={}
    files={}
    for f in sorted(glob.glob('/home/claude/refl/content/a1-core/bank/source/batch*.json')):
        data=json.load(open(f)); files[f]=data
        for ti,t in enumerate(data):
            kinds=defaultdict(set)
            for k in t['tasks']: kinds[k['family']].add(k['type'])
            cnt=defaultdict(int)
            for i,k in enumerate(t['tasks']):
                fam=k['family']
                if len(kinds[fam])>1: fam=f"{fam}.{'choice' if k['type']=='choice' else 'gap'}"
                cnt[fam]+=1
                out[f"a1.{fam}.{cnt[fam]}"]=(f,ti,i,k)
    return out,files
