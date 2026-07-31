from django.contrib import admin
from .models import *
admin.site.register([Profile,Machine,Notification,Report,WarehouseItem,EnergyReading,Prediction,UserSettings])
