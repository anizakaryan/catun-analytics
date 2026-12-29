"""Catun: reproducible, wholly synthetic dataset.
Python 3.10+; standard library only. Run to regenerate 02_insert_data.sql.
All districts are real names; area values are illustrative, not official.
Addresses, people, facilities, observations and finances are fictional.
Snapshot date: 2026-11-30. Event window: 2024-01-01 to 2026-11-30.
"""
from collections import defaultdict, Counter
from datetime import date, datetime, timedelta
from calendar import monthrange
from pathlib import Path
import random

R = random.Random(20261223)
START, END = date(2024,1,1), date(2026,11,30)
D = timedelta(days=1)
MONTHS = [date(y,m,1) for y in range(2024,2027) for m in range(1,13) if date(y,m,1)<=END]
DAYS = [START + i*D for i in range((END-START).days+1)]
DIST = [('Ajapnyak',25.8),('Arabkir',12.4),('Avan',7.3),('Davtashen',6.5),
        ('Erebuni',48.0),('Kentron',13.4),('Malatia-Sebastia',25.8),('Nor Nork',14.5),
        ('Nork-Marash',4.6),('Nubarashen',17.3),('Shengavit',40.6),('Kanaker-Zeytun',8.1)]
WEIGHTS = [10,10,6,5,11,11,13,10,4,3,12,6]
DIST_IDS = list(range(1,13))
CATEGORIES = ['Food','Medical','Shelter','Feeding Station','Salary','Transport','Administration']
T = {}
def put(table, cols, rows):
    T[table] = (cols.split(), rows)
def day(lo,hi):
    assert lo<=hi, (lo,hi)
    return lo+R.randrange((hi-lo).days+1)*D
def district():
    return R.choices(DIST_IDS,WEIGHTS)[0]
def monthend(m):
    return m.replace(day=monthrange(m.year,m.month)[1])
def mkmonth(d):
    return d.replace(day=1)
def money(x):
    return max(100,round(x/100)*100)
def monthday(m):
    return day(m,monthend(m))
def pick_weighted(values, weights):
    return R.choices(values,weights)[0]

put('Districts','district_id district_name area_km2',[(i,n,a) for i,(n,a) in enumerate(DIST,1)])

# Staff: early core teams in every district; others join over time.
first = ['Ani','Mariam','Lilit','Nare','Anna','Hasmik','Sona','Arpi','Nune','Sargis','Aram','David','Hayk','Tigran','Gor','Narek','Mher']
last = ['Petrosyan','Harutyunyan','Sargsyan','Grigoryan','Hakobyan','Karapetyan','Manukyan','Ghazaryan','Vardanyan','Stepanyan']
roles = ['Coordinator','Feeding Assistant','Veterinarian','Adoption Coordinator','Facility Technician']
staff=[]
for i in range(1,151):
    core=i<=48
    did=(i-1)%12+1 if core else district()
    role=roles[((i-1)//12)%4] if core else pick_weighted(roles,[8,46,10,18,18])
    # Core roster: guaranteed feeder and adoption coordinator in every district.
    paid=role in ('Coordinator','Veterinarian') or R.random()<0.28
    start=START if core else day(START, date(2026,8,1))
    end=None if core or R.random()<.86 else day(start,END)
    pay=money(R.uniform(150000,320000)) if paid else None
    staff.append((i,did,R.choice(first),R.choice(last),'Employee' if paid else 'Volunteer',role,start,end,pay))
put('Staff','staff_id district_id first_name last_name staff_type role start_date end_date monthly_salary',staff)
def active_staff(did,when,role):
    local=[s for s in staff if s[1]==did and s[5]==role and s[6]<=when and (s[7] is None or when<=s[7])]
    if not local:
        local=[s for s in staff if s[5]==role and s[6]<=when and (s[7] is None or when<=s[7])]
    assert local
    return R.choice(local)[0]

# Cat registration: early cohorts plus continuing registration.
names=['Parchik','Luna','Salem','Miso','Mochi','Nala','Mimi','Tosha','Pepper','Sima','Oliver','Milo','Murka','Lily','Biscuit','Shadow','Tiger','Snow','Peach','Leo']
base=[]
for i in range(1,3001):
    reg=day(START,date(2026,9,30)) if R.random()<.70 else day(START,date(2024,6,30))
    birth=None if R.random()<.04 else reg-timedelta(days=R.randint(70,3300))
    base.append([i,None if R.random()<.25 else R.choice(names),district(),pick_weighted(['Male','Female','Unknown'],[48,48,4]),birth,reg])
# Adopt younger cats more often, with enough time for medical histories.
eligible=[c for c in base if c[5]<=END-14*D]
adopt_dates={}
while len(adopt_dates)<600:
    c=R.choice(eligible)
    if c[0] in adopt_dates: continue
    years=(c[5]-c[4]).days/365 if c[4] else 3
    if R.random() > (0.85 if years<2 else .34): continue
    adopt_dates[c[0]]=min(END,c[5]+timedelta(days=R.randint(14,330)))
adoptions=[]
for cid,dt in sorted(adopt_dates.items(),key=lambda x:(x[1],x[0])):
    did=base[cid-1][2]
    adoptions.append((len(adoptions)+1,cid,active_staff(did,dt,'Adoption Coordinator'),R.randint(1,540),dt))
put('Adoptions','adoption_id cat_id staff_id adopter_id adoption_date',adoptions)
cats=[]; medical=[]
clinics=['North Clinic (fictional)','Central Clinic (fictional)','West Clinic (fictional)','East Clinic (fictional)']
for c in base:
    cid,name,did,gender,birth,reg=c
    limit=adopt_dates.get(cid,END)
    # Cohort and district rates intentionally vary, not facts about real cats.
    p=.40+.025*did
    sterilized=R.random()<p
    preexisting=sterilized and R.random()<.12
    ster_date=None
    if sterilized and not preexisting:
        earliest=max(reg,(birth+timedelta(days=150)) if birth else reg)
        if earliest<=limit:
            ster_date=day(earliest,limit)
            medical.append((cid,'Sterilization',ster_date,R.choice(clinics),'Completed'))
        else: sterilized=False
    st='Sterilized' if sterilized else pick_weighted(['Not sterilized','Unknown'],[84,16])
    status='Adopted' if cid in adopt_dates else pick_weighted(['Stray','Fostered','Missing','Deceased'],[90,5,3,2])
    cats.append(tuple(c+[ster_date,status,st]))
# Additional medical visits; no encounters after adoption. Date of death/missing
# is not modeled: these statuses are snapshot only, not historical transitions.
while len(medical)<5000:
    c=R.choice(cats); cid=c[0]; dt=day(c[5],adopt_dates.get(cid,END))
    proc=pick_weighted(['Vaccination','Deworming','Checkup','Treatment','Surgery'],[28,26,24,19,3])
    # Ongoing only near snapshot for non-adopted animals.
    out=pick_weighted(['Completed','Follow-up required','Ongoing'],[84,11,5])
    if out=='Ongoing' and (cid in adopt_dates or dt<END-21*D): out='Completed'
    medical.append((cid,proc,dt,R.choice(clinics),out))
medical.sort(key=lambda x:(x[2],x[0],x[1]))
put('Cats','cat_id cat_name district_id gender estimated_birth_date registration_date sterilization_date status sterilization_status',cats)
put('MedicalRecords','medical_id cat_id procedure_type procedure_date clinic_name outcome',[(i,*r) for i,r in enumerate(medical,1)])

# Census estimates are not exact counts of Cats rows; ensure plausible scale.
surveys=[]
for d in DIST_IDS:
    baseline=165+WEIGHTS[d-1]*28
    slope=R.uniform(-2.7,3.6)
    for idx,m in enumerate(MONTHS):
        dt=monthend(m)
        known=sum(c[2]==d and c[5]<=dt and (c[0] not in adopt_dates or adopt_dates[c[0]]>dt) for c in cats)
        seasonal=25 if m.month in (6,7,8,9) else -8 if m.month in (12,1,2) else 0
        est=max(known+30,round(baseline+slope*idx+seasonal+R.gauss(0,9)))
        surveys.append((d,dt,est))
put('DistrictSurveys','survey_id district_id survey_date estimated_cat_count',[(i,*r) for i,r in enumerate(surveys,1)])

# Facilities: guarantee every district starts with both types.
fac=[]
for i in range(1,181):
    kind='Feeding station' if i<=100 else 'Shelter'
    offset=i-1 if i<=100 else i-101
    did=offset%12+1 if offset<24 else district()
    inst=START if offset<24 else day(START,date(2026,10,15))
    end=None if offset<12 or R.random()<.90 else day(inst,END)
    status='Inactive' if end else pick_weighted(['Active','Maintenance'],[94,6])
    cap=R.randint(8,28) if kind=='Feeding station' else R.randint(2,6)
    # Explicitly fictional locations rather than real residential addresses.
    fac.append((i,did,kind,f'{DIST[did-1][0]} | simulated site {i:03}',inst,cap,status,end))
put('Facilities','facility_id district_id facility_type address installation_date capacity status deactivation_date',fac)

# Sample unique facility/day/time slots, intentionally leave some stations
# under-served. Winter portions are larger; no implied measured consumption.
slots=[]
for f in fac[:100]:
    for dt in DAYS:
        if not (f[4]<=dt and (f[7] is None or dt<f[7])):continue
        for hr in (8,17):
            # weighted exponential keys, select fixed total without replacement
            weight=.45 if f[0]%9==0 else 1.35 if f[0]%5==0 else 1
            slots.append((R.random()**(1/weight),f[0],dt,hr))
assert len(slots)>=60000
chosen=sorted(sorted(slots,reverse=True)[:60000],key=lambda a:(a[2],a[3],a[1]))
feed=[]
for _,fid,dt,hr in chosen:
    f=fac[fid-1]; typ=pick_weighted(['Dry','Wet','Mixed'],[66,12,22])
    factor=1.22 if dt.month in (12,1,2) else 1
    kg=round(max(.2,f[5]*.075*factor*R.uniform(.68,1.35)*(1.5 if typ=='Wet' else 1)),2)
    feed.append((len(feed)+1,fid,active_staff(f[1],dt,'Feeding Assistant'),datetime.combine(dt,datetime.min.time()).replace(hour=hr,minute=R.randint(0,45)),kg,typ))
put('FeedingLogs','feeding_id facility_id staff_id feeding_datetime food_kg food_type',feed)

# Expenses tied to operational activity and salary roster, with remaining
# expenses for maintenance, transport, supplies and administration.
exp=[]; food_month=defaultdict(float)
for f in feed:
    food_month[(fac[f[1]-1][1],mkmonth(f[3].date()))]+=f[4]*(1200 if f[5]=='Wet' else 680 if f[5]=='Dry' else 850)
for (d,m),amount in food_month.items():
    exp.append((d,monthend(m),'Food',money(amount)))
for s in staff:
    if s[8] is None: continue
    for m in MONTHS:
        lo=max(s[6],m); hi=min(s[7] or END,monthend(m))
        if lo<=hi:
            exp.append((s[1],hi,'Salary',money(s[8]*(hi-lo).days/monthrange(m.year,m.month)[1]+s[8]/monthrange(m.year,m.month)[1])))
# Medical expenses are monthly aggregated records, not separate duplicate costs.
med_month=defaultdict(float)
fees={'Sterilization':14500,'Vaccination':4500,'Deworming':2300,'Checkup':3200,'Treatment':10000,'Surgery':26000}
for cid,proc,dt,_,__ in medical:
    med_month[(cats[cid-1][2],mkmonth(dt))]+=fees[proc]*R.uniform(.8,1.25)
for (d,m),amt in med_month.items():
    exp.append((d,monthend(m),'Medical',money(amt)))
for f in fac:
    exp.append((f[1],f[4],'Shelter' if f[2]=='Shelter' else 'Feeding Station',money(R.uniform(15000,65000))))
for m in MONTHS:
    exp.append((None,monthend(m),'Administration',money(R.uniform(55000,170000))))
assert len(exp)<8000, len(exp)
while len(exp)<8000:
    m=R.choice(MONTHS); cat=pick_weighted(['Shelter','Feeding Station','Transport','Administration'],[25,25,40,10])
    d=None if cat=='Administration' and R.random()<.35 else district()
    exp.append((d,monthday(m),cat,money(R.uniform(1500,42000))))
exp.sort(key=lambda a:(a[1],a[0] or 0,a[2]))
put('Expenses','expense_id district_id expense_date expense_category amount',[(i,*x) for i,x in enumerate(exp,1)])

# Planned budget generated from a modeled monthly cost baseline, with
# variation. This synthetic assumption means variances are illustrative.
actual=defaultdict(int)
for d,dt,c,amount in exp: actual[d,mkmonth(dt),c]+=amount
bud=[]
for m in MONTHS:
    for d in DIST_IDS+[None]:
        for c in (CATEGORIES if d is not None else ['Administration']):
            a=actual[d,m,c]
            prior=actual.get((d,MONTHS[MONTHS.index(m)-1],c),0) if m!=MONTHS[0] else a
            expected=.65*a+.35*prior
            plan=money(expected*R.uniform(.77,1.22)) if expected else 0
            bud.append((d,m,c,plan))
put('Budgets','budget_id district_id budget_month expense_category allocated_amount',[(i,*x) for i,x in enumerate(bud,1)])

# Donor identity/type consistent. Repeat donors; year-end increase. Calibrate
# monthly donations to cost scale so funding gaps are plausible, not facts.
types={i:pick_weighted(['Individual','Business','Grant'],[94,5,1]) for i in range(1,1601)}
monthly_cost=Counter()
for d,dt,c,amt in exp: monthly_cost[mkmonth(dt)]+=amt
don=[]
for i in range(7000):
    donor=R.randint(1,1600); typ=types[donor]
    m=pick_weighted(MONTHS,[1.65 if m.month in (11,12) else 1 for m in MONTHS])
    amt=R.uniform(2500,25000) if typ=='Individual' else R.uniform(75000,350000) if typ=='Business' else R.uniform(450000,1900000)
    don.append((donor,typ,R.choice(DIST_IDS) if R.random()<.36 else None,monthday(m),amt,pick_weighted(['Food','Medical','Shelter','General'],[28,26,14,32])))
totals=Counter()
for *_,dt,amt,purpose in don: totals[mkmonth(dt)]+=amt
ratios={m:monthly_cost[m]*R.uniform(.82,1.18)/totals[m] for m in MONTHS}
don=[(id,typ,did,dt,money(amt*ratios[mkmonth(dt)]),purpose) for id,typ,did,dt,amt,purpose in don]
don.sort(key=lambda x:x[3])
put('Donations','donation_id donor_id donor_type district_id donation_date amount purpose',[(i,*x) for i,x in enumerate(don,1)])

ORDER=['Districts','Cats','DistrictSurveys','Facilities','Staff','FeedingLogs','MedicalRecords','Adoptions','Donations','Expenses','Budgets']
# Cross-table integrity checks supplement the SQL Server constraints.
sizes=dict(Districts=12,Cats=3000,DistrictSurveys=420,Facilities=180,Staff=150,FeedingLogs=60000,MedicalRecords=5000,Adoptions=600,Donations=7000,Expenses=8000,Budgets=2975)
for name,(cols,rows) in T.items():
    assert len(rows)==sizes[name],(name,len(rows))
    assert len({r[0] for r in rows})==len(rows)
    assert all(len(r)==len(cols) for r in rows)
    assert all(r[cols.index('district_id')] in DIST_IDS+[None] for r in rows) if 'district_id' in cols else True
    for col,ref in [('cat_id','Cats'),('facility_id','Facilities'),('staff_id','Staff')]:
        if col in cols and name!=ref:
            assert all(1<=r[cols.index(col)]<=sizes[ref] for r in rows)
assert len({(r[1],r[2]) for r in T['DistrictSurveys'][1]})==420
assert len(set(adopt_dates))==600
assert all((c[7]=='Adopted')==(c[0] in adopt_dates) for c in cats)
for cid,proc,dt,_,out in medical:
    assert cats[cid-1][5]<=dt<=adopt_dates.get(cid,END)
    if proc=='Sterilization': assert cats[cid-1][6]==dt and out=='Completed'
for c in cats:
    assert c[4] is None or c[4]<=c[5]
    assert c[6] is None or c[8]=='Sterilized'
for _,fid,sid,dt,kg,typ in feed:
    f,s=fac[fid-1],staff[sid-1]
    assert f[2]=='Feeding station' and f[4]<=dt.date() and (f[7] is None or dt.date()<f[7])
    assert s[6]<=dt.date() and (s[7] is None or dt.date()<=s[7]) and kg>0
assert len({(r[1],r[3]) for r in feed})==60000
for _,cid,sid,_,dt in adoptions:
    s=staff[sid-1]
    assert cats[cid-1][5]<=dt<=END and s[6]<=dt and (s[7] is None or dt<=s[7])
assert len({(d,m,c) for d,m,c,_ in bud})==len(bud)
assert all((d,mkmonth(dt),c) in {(d2,m,c2) for d2,m,c2,_ in bud} for d,dt,c,_ in exp)
assert all(amt>0 and START<=dt<=END for _,_,_,dt,amt,_ in don)
# T-SQL literals, Unicode-safe; 500-row batches below SQL Server's 1000 limit.
def literal(v):
    if v is None:return 'NULL'
    if isinstance(v,datetime):return "'"+v.isoformat(timespec='seconds')+"'"
    if isinstance(v,date):return "'"+v.isoformat()+"'"
    if isinstance(v,str):return "N'"+v.replace("'","''")+"'"
    return str(v)
out=Path(__file__).resolve().parent/'02_insert_data.sql'
with out.open('w',encoding='utf-8-sig',newline='\n') as f:
    f.write('-- Synthetic data only. Run 01_create_database.sql first.\nUSE Catun;\nGO\nSET NOCOUNT ON;\nSET XACT_ABORT ON;\n')
    f.write('IF '+ ' OR '.join(f'EXISTS (SELECT 1 FROM dbo.[{n}])' for n in ORDER)+"\n    THROW 50002, 'Tables are not empty. Data load cancelled to avoid duplicates.', 1;\n")
    f.write('BEGIN TRY\nBEGIN TRANSACTION;\n')
    for name in ORDER:
        cols,rows=T[name]
        f.write(f'\n-- {name}: {len(rows)} rows\nSET IDENTITY_INSERT dbo.[{name}] ON;\n')
        for start in range(0,len(rows),500):
            f.write('INSERT INTO dbo.['+name+'] ('+', '.join('['+c+']' for c in cols)+') VALUES\n')
            f.write(',\n'.join('('+', '.join(map(literal,r))+')' for r in rows[start:start+500])+';\n')
        f.write(f'SET IDENTITY_INSERT dbo.[{name}] OFF;\n')
    f.write('COMMIT;\nEND TRY\nBEGIN CATCH\n    IF @@TRANCOUNT > 0 ROLLBACK;\n    THROW;\nEND CATCH;\nGO\n')
    f.write('\n-- Check that every table has the expected row count.\n')
    f.write('\nUNION ALL\n'.join(f"SELECT '{n}' AS table_name, COUNT(*) AS row_count, {sizes[n]} AS expected_count FROM dbo.[{n}]" for n in ORDER)+';\n')
print('Validated synthetic rows:',sum(sizes.values()))
for name in ORDER:print(name,len(T[name][1]))
print('Wrote',out)
