from django.contrib.auth.models import User
from rest_framework import serializers
from .models import *
class UserSerializer(serializers.ModelSerializer):
    class Meta: model=User; fields=('id','username','email','first_name','last_name')
class RegisterSerializer(serializers.ModelSerializer):
    password=serializers.CharField(write_only=True,min_length=8)
    class Meta: model=User; fields=('username','email','password','first_name','last_name')
    def create(self,data): return User.objects.create_user(**data)
class ProfileSerializer(serializers.ModelSerializer):
    username=serializers.CharField(source='user.username',read_only=True); email=serializers.EmailField(source='user.email',read_only=True)
    class Meta: model=Profile; fields=('username','email','department','location')
class MachineSerializer(serializers.ModelSerializer):
    class Meta: model=Machine; fields=('id','name','status','temperature','power','vibration','prediction','confidence','created_at','updated_at'); read_only_fields=('id','created_at','updated_at')
class NotificationSerializer(serializers.ModelSerializer):
    class Meta: model=Notification; fields=('id','title','message','severity','is_read','created_at')
class ReportSerializer(serializers.ModelSerializer):
    class Meta: model=Report; fields=('id','name','report_type','status','download_url','created_at')
class WarehouseSerializer(serializers.ModelSerializer):
    class Meta: model=WarehouseItem; fields=('id','sku','name','quantity','reorder_level','updated_at')
class EnergySerializer(serializers.ModelSerializer):
    class Meta: model=EnergyReading; fields=('id','consumed_kwh','saved_kwh','efficiency','created_at')
class PredictionSerializer(serializers.ModelSerializer):
    machine_name=serializers.CharField(source='machine.name',read_only=True)
    class Meta: model=Prediction; fields=('id','machine','machine_name','prediction','confidence','recommended_action','created_at')
class SettingsSerializer(serializers.ModelSerializer):
    class Meta: model=UserSettings; fields=('email_alerts','theme','refresh_interval')
