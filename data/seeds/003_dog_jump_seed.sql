-- Reference seed; replace UUIDs in real migration/fixture system.
-- Intentionally limited to non-sensitive synthetic data.
begin;
insert into taxonomy.topic(stable_code,name_vi,name_en,path,status,version)
values ('TOPIC.FAMILIAR_ANIMALS','Động vật quen thuộc','Familiar animals','content.animals.familiar','APPROVED','1.0.0')
on conflict (stable_code) do nothing;

insert into knowledge.predicate(stable_code,label_vi,label_en,allowed_subject_types,allowed_object_types)
values ('CAN_DO','có thể','can do',array['ENTITY'],array['ACTION'])
on conflict (stable_code) do nothing;

-- Domain records for DOG and JUMP are normally created through Core API and version workflow.
commit;
