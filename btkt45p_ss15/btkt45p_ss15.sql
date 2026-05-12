create database StudentManagement;
use StudentManagement;
-- thông tin sinh viên
create table students (
	student_id varchar(5) primary key,
    full_name varchar(50) not null,
    total_debt decimal(10,2) default 0
);
-- bảng môn học
create table subjects (
	subject_id varchar(5) primary key,
    subject_name varchar(50) not null,
    credits int check( credits > 0)
);
-- bảng điểm số
create table grades (
	student_id varchar(5),
    subject_id varchar(5),
    primary key (student_id, subject_id),
    score decimal(4,2) check(score between 0 and 10),
    foreign key (student_id) references students(student_id),
    foreign key (subject_id) references subjects(subject_id)
);
-- bảng lịch sử điểm 
create table grade_log (
	log_id int primary key auto_increment,
    student_id varchar(5),
    old_score decimal(4,2),
    new_score decimal(4,2),
    change_date datetime default current_timestamp,
    foreign key (student_id) references students(student_id)
);

-- thêm dữ liệu 
INSERT INTO students (student_id, full_name, total_debt) VALUES
('SV01', 'Nguyen Van An', 6000000),
('SV03', 'Tran Minh Duc', 3000000),
('SV04', 'Le Thu Ha', 0);


INSERT INTO subjects (subject_id, subject_name, credits) VALUES
('MH01', 'Co so du lieu', 3),
('MH02', 'Lap trinh Java', 4),
('MH03', 'Thiet ke Web', 3);


INSERT INTO grades (student_id, subject_id, score) VALUES
('SV01', 'MH01', 8.5),
('SV01', 'MH02', 3.5),
('SV03', 'MH01', 7.0),
('SV04', 'MH03', 2.5);
-- phần A 
-- Câu 1:
DELIMITER $$
create trigger tg_check_score
before insert
on grades 
for each row
begin
	if new.score  < 0 then 
		set new.score = 0;
	elseif new.score > 10 then 
		set new.score = 10;
	end if;
	INSERT INTO grades (student_id, subject_id, score)
    values (new.student_id, new.subject_id, new.score);
end $$ 
DELIMITER ;

-- câu 2 
DELIMITER $$
create procedure create_students (in students_id_in varchar(5), in full_name_in varchar(50), in total_debt_in decimal(10,2))
begin 
	start transaction;
    insert into students (student_id, full_name, total_debt)
    values 
    (students_id_in, full_name_in, total_debt_in);
    commit;
end $$
DELIMITER ;
-- test
call create_students ( 'SV02', 'Ha Bich Ngoc', 5000000);
select * from students;

-- phần B: 
-- câu 3: 
DELIMITER $$
create trigger tg_log_grade_update 
after update
on grades 
for each row
begin 
	
	insert into grade_log (student_id, old_score, new_score, change_date)
    value 
    (old.student_id, old.old_score, new.new_score, now());
end $$
DELIMITER ;
-- câu 4:
DELIMITER $$
create procedure sp_pay_tuition (in student_id_in varchar(5), in total_debt_in decimal(10,2) )
begin
    declare save_total_debt decimal(10,2);
	start transaction;
    select total_debt into save_total_debt
    from students 
    where student_id = student_id_in;
    if total_debt_in < save_total_debt then 
		rollback;
	else
    update students 
    set total_debt = total_debt - total_debt_in
    where student_id = student_id_in;
    commit;
    end if;
end $$
DELIMITER ;
-- test 

-- câu 5: 
DELIMITER $$
create trigger tg_prevent_pass_update
before update on grades
for each row
begin

    if old.score >= 4.0 then

        signal sqlstate '45000'
        set message_text = 'KHONG DUOC SUA DIEM DA QUA MON';

    end if;

end $$
-- test
update grades
set score = 9
where student_id = 'SV01'
and subject_id = 'MH01';

