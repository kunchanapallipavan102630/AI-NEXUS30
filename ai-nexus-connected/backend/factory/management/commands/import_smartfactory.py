"""Safely maps SmartFactory legacy MySQL data to the live JWT API."""
from decimal import Decimal
from django.contrib.auth.models import User
from django.core.management.base import BaseCommand, CommandError
from django.db import connection, transaction
from factory.models import EnergyReading, Machine, Notification, Prediction, Profile, Report, UserSettings, WarehouseItem

class Command(BaseCommand):
    help = 'Import SmartFactory records after loading database/SmartFactory_Database.sql.'
    def add_arguments(self, parser):
        parser.add_argument('--username', default='admin')
        parser.add_argument('--password', required=True, help='Secure JWT password; plaintext legacy passwords are never imported.')
    def query(self, sql):
        with connection.cursor() as c:
            c.execute(sql); return [dict(zip([x[0] for x in c.description], row)) for row in c.fetchall()]
    @transaction.atomic
    def handle(self, *args, **options):
        users=self.query('SELECT full_name,email FROM `Users` ORDER BY id LIMIT 1')
        if not users: raise CommandError('No SmartFactory Users found. Import the SQL dump first.')
        legacy=users[0]; user,_=User.objects.get_or_create(username=options['username'])
        user.email=legacy['email']; user.first_name=legacy['full_name'].split()[0]; user.set_password(options['password']); user.save()
        Profile.objects.update_or_create(user=user,defaults={'department':'Factory Operations','location':'Hyderabad, India'}); UserSettings.objects.get_or_create(user=user)
        machines=self.query('''SELECT m.id,m.machine_name,m.status,h.prediction,h.health_score,
            COALESCE((SELECT sr.temperature FROM `Sensor_Readings` sr JOIN `Sensors` s ON s.id=sr.sensor_id WHERE s.machine_id=m.id ORDER BY sr.timestamp DESC LIMIT 1),0) temperature,
            COALESCE((SELECT sr.vibration FROM `Sensor_Readings` sr JOIN `Sensors` s ON s.id=sr.sensor_id WHERE s.machine_id=m.id ORDER BY sr.timestamp DESC LIMIT 1),0) vibration,
            COALESCE((SELECT eu.power FROM `Energy_Usage` eu WHERE eu.machine_id=m.id ORDER BY eu.timestamp DESC LIMIT 1),0) power
            FROM `Machines` m LEFT JOIN `Machine_Health` h ON h.machine_id=m.id''')
        mapped={}
        for x in machines:
            m,_=Machine.objects.update_or_create(owner=user,name=x['machine_name'],defaults={'status':'Online' if x['status']=='Active' else 'Offline','temperature':x['temperature'],'power':x['power'],'vibration':'High' if Decimal(str(x['vibration'] or 0))>=2 else 'Normal','prediction':x['prediction'] or 'Unknown','confidence':int(x['health_score'] or 0)})
            mapped[x['id']]=m; Prediction.objects.update_or_create(machine=m,prediction=x['prediction'] or 'Unknown',defaults={'confidence':int(x['health_score'] or 0),'recommended_action':'Review planned maintenance and machine health.'})
        for x in self.query('SELECT p.sku,p.product_name,COALESCE(i.stock_quantity,p.quantity,0) quantity FROM `Products` p LEFT JOIN `Inventory` i ON i.product_id=p.id'):
            WarehouseItem.objects.update_or_create(owner=user,sku=x['sku'],defaults={'name':x['product_name'],'quantity':x['quantity'],'reorder_level':100})
        for x in self.query('SELECT eu.energy,COALESCE(er.expected_savings,0) saved,COALESCE(pr.efficiency,0) efficiency FROM `Energy_Usage` eu LEFT JOIN `Energy_Recommendations` er ON er.machine_id=eu.machine_id LEFT JOIN `Production` pr ON pr.machine_id=eu.machine_id'):
            EnergyReading.objects.create(owner=user,consumed_kwh=x['energy'] or 0,saved_kwh=x['saved'] or 0,efficiency=x['efficiency'] or 0)
        for x in self.query('SELECT report_type,file_path FROM `Reports`'):
            Report.objects.update_or_create(user=user,name=x['report_type'],defaults={'report_type':x['report_type'],'status':'ready','download_url':x['file_path'] or ''})
        for x in self.query('SELECT title,message,type,is_read FROM `Notifications`'):
            Notification.objects.update_or_create(user=user,title=x['title'],defaults={'message':x['message'] or '','severity':x['type'] or 'info','is_read':bool(x['is_read'])})
        self.stdout.write(self.style.SUCCESS(f'Imported live SmartFactory data: {len(mapped)} machines.'))
