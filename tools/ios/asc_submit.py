import os,time,requests,jwt
key=os.environ['ASC_KEY_P8']; kid=os.environ['ASC_KEY_ID']; iss=os.environ['ASC_ISSUER_ID']
tok=jwt.encode({'iss':iss,'iat':int(time.time()),'exp':int(time.time())+1200,'aud':'appstoreconnect-v1'},key,algorithm='ES256',headers={'kid':kid,'typ':'JWT'})
H={'Authorization':f'Bearer {tok}','Content-Type':'application/json'}; B='https://api.appstoreconnect.apple.com'
def call(m,p,body=None,**kw):
    r=requests.request(m,B+p,headers=H,json=body,params=kw); print(m,p,r.status_code,r.text[:3000] if r.status_code>=300 else ''); return r
app=call('GET','/v1/apps',**{'filter[bundleId]':'com.roidnet.learnarabic'}).json()['data'][0]
vers=call('GET',f"/v1/apps/{app['id']}/appStoreVersions",**{'filter[platform]':'IOS','limit':5}).json()['data']
v=vers[0]; print('version',v['attributes'].get('versionString'),v['attributes'].get('appStoreState'),v['id'])

# Free app pricing (APP_PRICING_REQUIRED blocker)
pts=call('GET',f"/v1/apps/{app['id']}/appPricePoints",**{'filter[territory]':'USA','limit':200})
free=[p for p in pts.json().get('data',[]) if float(p['attributes'].get('customerPrice',1))==0]
print('free price points',len(free))
if free:
    r=call('POST','/v1/appPriceSchedules',{'data':{'type':'appPriceSchedules','relationships':{'app':{'data':{'type':'apps','id':app['id']} },'baseTerritory':{'data':{'type':'territories','id':'USA'}},'manualPrices':{'data':[{'type':'appPrices','id':'${price1}'}]}}},'included':[{'type':'appPrices','id':'${price1}','attributes':{'startDate':None},'relationships':{'appPricePoint':{'data':{'type':'appPricePoints','id':free[0]['id']}}}}]})
    print('price schedule',r.status_code)

sub=call('POST','/v1/reviewSubmissions',{'data':{'type':'reviewSubmissions','attributes':{'platform':'IOS'},'relationships':{'app':{'data':{'type':'apps','id':app['id']}}}}})
if sub.status_code>=300: raise SystemExit(1)
sid=sub.json()['data']['id']
item=call('POST','/v1/reviewSubmissionItems',{'data':{'type':'reviewSubmissionItems','relationships':{'reviewSubmission':{'data':{'type':'reviewSubmissions','id':sid}},'appStoreVersion':{'data':{'type':'appStoreVersions','id':v['id']}}}}})
r=call('PATCH',f'/v1/reviewSubmissions/{sid}',{'data':{'type':'reviewSubmissions','id':sid,'attributes':{'submitted':True}}})
print('submitted',r.status_code, r.json().get('data',{}).get('attributes') if r.status_code<300 else '')
