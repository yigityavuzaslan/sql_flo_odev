--SORU 1: Customers isimli bir veritabaný ve verilen veri setindeki deðiþkenleri içerecek FLO isimli bir tablo oluþturunuz.


--SORU 2: Kaç farklý müþterinin alýþveriþ yaptýðýný gösterecek sorguyu yazýnýz.

select * from flo
select count(distinct master_id) from flo


--SORU 3: Toplam yapýlan alýþveriþ sayýsý ve ciroyu getirecek sorguyu yazýnýz.
select 
	sum(order_num_total_ever_online + order_num_total_ever_offline) as toplam_satis, 
	sum(customer_value_total_ever_offline + customer_value_total_ever_online) as toplam_ciro	
from flo

--SORU 4: Alýþveriþ baþýna ortalama ciroyu getirecek sorguyu yazýnýz.

select sum(customer_value_total_ever_offline + customer_value_total_ever_online) / sum(order_num_total_ever_online + order_num_total_ever_offline)
from flo

--SORU 5: En son alýþveriþ yapýlan kanal (last_order_channel) üzerinden yapýlan alýþveriþlerin toplam ciro ve alýþveriþ sayýlarýný
--getirecek sorguyu yazýnýz.

select 
	last_order_channel,
	sum(order_num_total_ever_online + order_num_total_ever_offline) as toplam_satis, 
	sum(customer_value_total_ever_offline + customer_value_total_ever_online) as toplam_ciro	
from flo
group by last_order_channel
order by toplam_satis desc


--SORU 6: Store type kýrýlýmýnda elde edilen toplam ciroyu getiren sorguyu yazýnýz.
select * from flo

select
	store_type,
	sum(customer_value_total_ever_offline + customer_value_total_ever_online) as toplam_ciro
from flo
group by store_type


--SORU 7: Yýl kýrýlýmýnda alýþveriþ sayýlarýný getirecek sorguyu yazýnýz (Yýl olarak müþterinin ilk alýþveriþ tarihi (first_order_date) yýlýný
--baz alýnýz)

select 
	year(first_order_date),
	sum(order_num_total_ever_online + order_num_total_ever_offline) as toplam_satis
from flo
group by year(first_order_date)
order by year(first_order_date) asc


--SORU 8: En son alýþveriþ yapýlan kanal kýrýlýmýnda alýþveriþ baþýna ortalama ciroyu hesaplayacak sorguyu yazýnýz. 

select
	sum(order_num_total_ever_online + order_num_total_ever_offline) as toplam_satis, 
	sum(customer_value_total_ever_offline + customer_value_total_ever_online) as toplam_ciro,
	round(sum(customer_value_total_ever_offline + customer_value_total_ever_online) / sum(order_num_total_ever_online + order_num_total_ever_offline),2)
from flo
group by last_order_channel


--SORU 9: Son 12 ayda en çok ilgi gören kategoriyi getiren sorguyu yazýnýz.

select * from flo
select 
	interested_in_categories_12,
	count(*) as frekans
from flo
group by interested_in_categories_12
order by frekans desc

--SORU 10: En çok tercih edilen store_type bilgisini getiren sorguyu yazýnýz.

select 
	store_type,
	count(*) frekans
from flo
group by store_type
order by frekans desc

--SORU 11: En son alýþveriþ yapýlan kanal (last_order_channel) bazýnda, en çok ilgi gören kategoriyi ve bu kategoriden ne kadarlýk
--alýþveriþ yapýldýðýný getiren sorguyu yazýnýz.
select * from flo

select distinct last_order_channel,
	(select top 1
		interested_in_categories_12
	from flo
	where last_order_channel=f.last_order_channel
	group by interested_in_categories_12
	order by sum(order_num_total_ever_online+order_num_total_ever_offline) desc
	) as kategori,
	(select top 1
		sum(order_num_total_ever_online+order_num_total_ever_offline)
		from flo
		where last_order_channel=f.last_order_channel
		group by interested_in_categories_12
		order by sum(order_num_total_ever_online+order_num_total_ever_offline) desc
	) as alýsveris_sayisi


from flo f


--SORU 12: En çok alýþveriþ yapan kiþinin ID’ sini getiren sorguyu yazýnýz.

select top 1 master_id ,
sum(order_num_total_ever_online+order_num_total_ever_offline) from flo
group by master_id
order by sum(order_num_total_ever_online+order_num_total_ever_offline)



--SORU 13: En çok alýþveriþ yapan kiþinin alýþveriþ baþýna ortalama cirosunu ve alýþveriþ yapma gün ortalamasýný (alýþveriþ sýklýðýný)
--getiren sorguyu yazýnýz.
select * , ROUND((D.TOPLAM_CÝRO / D.TOPLAM_SÝPARÝS_SAYÝSÝ),2)
	as  siparis_basina_ort
from 
	(select top 1 
	master_id,
	sum(customer_value_total_ever_offline+customer_value_total_ever_online) TOPLAM_CÝRO,
	SUM(order_num_total_ever_offline+order_num_total_ever_online) TOPLAM_SÝPARÝS_SAYÝSÝ
	from flo
	group by master_id
	order by TOPLAM_CÝRO DESC
) D



--SROU 14: En çok alýþveriþ yapan (ciro bazýnda) ilk 100 kiþinin alýþveriþ yapma gün ortalamasýný (alýþveriþ sýklýðýný) getiren sorguyu
--yazýnýz.

select 
	D.master_id,
	D.TOPLAM_CÝRO,
	D.TOPLAM_SÝPARÝS_SAYÝSÝ,
	ROUND((D.TOPLAM_CÝRO / D.TOPLAM_SÝPARÝS_SAYÝSÝ),2) as  siparis_basina_ort,
	datediff(DAY,first_order_date,last_order_date) as alisveris_gun_fark,
	round((datediff(DAY, first_order_date, last_order_date)/D.TOPLAM_SÝPARÝS_SAYÝSÝ),1) AS alisveris_gun_ort
from 
	(select top 100 
	master_id,
	first_order_date,
	last_order_date,
	sum(customer_value_total_ever_offline+customer_value_total_ever_online) TOPLAM_CÝRO,
	SUM(order_num_total_ever_offline+order_num_total_ever_online) TOPLAM_SÝPARÝS_SAYÝSÝ
	from flo
	group by master_id,first_order_date,last_order_date
	order by TOPLAM_CÝRO DESC
)D


--SORU 15: En son alýþveriþ yapýlan kanal (last_order_channel) kýrýlýmýnda en çok alýþveriþ yapan müþteriyi getiren sorguyu yazýnýz.

select distinct last_order_channel,
	(select top 1
		master_id
	from flo
	where last_order_channel=f.last_order_channel
	group by master_id
	order by sum(customer_value_total_ever_offline+customer_value_total_ever_online) desc
	) en_cok_alisveris_yapan_musteri,
	(select top 1
			sum(customer_value_total_ever_offline+customer_value_total_ever_online) 
		from flo
		where last_order_channel=f.last_order_channel
		group by master_id
		order by sum(customer_value_total_ever_offline+customer_value_total_ever_online) desc
	) as ciro
from flo f



--SORU 16: En son alýþveriþ yapan kiþinin ID’ sini getiren sorguyu yazýnýz. (Max son tarihte birden fazla alýþveriþ yapan ID bulunmakta.
--Bunlarý da getiriniz.)

select 
	master_id,
	last_order_date
from flo
where last_order_date = (select MAX(last_order_date )
								from flo)
