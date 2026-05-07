create database miniprj;
use miniprj;

create table Users(
user_id int auto_increment primary key,
username varchar(50) unique not null,
password varchar(255) not null,
email varchar(100) unique not null,
created_at datetime default current_timestamp
);

create table Posts(
post_id int auto_increment primary key,
user_id int,
content text not null,
created_at datetime default current_timestamp,
foreign key (user_id) references Users(user_id) on delete cascade
);

create table Comments(
comment_id int auto_increment primary key,
post_id int,
user_id int,
content text not null,
created_at datetime default current_timestamp,
foreign key (post_id) references Posts(post_id) on delete cascade,
foreign key (user_id) references Users(user_id) on delete cascade
);

create table Friends(
user_id int,
friend_id int,
status varchar(20),
primary key (user_id, friend_id),
foreign key (user_id) references Users(user_id) on delete cascade,
foreign key (friend_id) references Users(user_id) on delete cascade,
check (user_id != friend_id),
check (status in ('pending','accepted'))
);

create table Likes(
user_id int,
post_id int,
primary key (user_id, post_id),
foreign key (user_id) references Users(user_id) on delete cascade,
foreign key (post_id) references Posts(post_id) on delete cascade
);

create index idx_post_created_at on Posts(created_at);

create view vw_user_info as
select user_id, username, email, created_at
from Users;

create view vw_post_statistics as
select
p.post_id,
p.content,
u.username,
count(distinct l.user_id) as total_likes,
count(distinct c.comment_id) as total_comments
from Posts p
join Users u on p.user_id = u.user_id
left join Likes l on p.post_id = l.post_id
left join Comments c on p.post_id = c.post_id
group by p.post_id, p.content, u.username;

delimiter //

create procedure sp_add_user(
in p_username varchar(50),
in p_password varchar(255),
in p_email varchar(100)
)
begin
if exists (select 1 from Users where email = p_email) then
select 'Email da duoc su dung' as message;
else
insert into Users(username, password, email)
values (p_username, p_password, p_email);
select 'Dang ky thanh cong' as message;
end if;
end//

create procedure sp_create_post(
in p_user_id int,
in p_content text,
out p_post_id int
)
begin
insert into Posts(user_id, content)
values (p_user_id, p_content);


set p_post_id = last_insert_id();


end//

create procedure sp_get_friends(
in p_user_id int,
in p_limit int,
in p_offset int
)
begin
select u.username, u.email
from Friends f
join Users u on f.friend_id = u.user_id
where f.user_id = p_user_id and f.status = 'accepted'
limit p_limit offset p_offset;
end//

delimiter ;

call sp_add_user('dat', '123', '[dat@gmail.com](mailto:dat@gmail.com)');

call sp_create_post(1, 'Hello world', @post_id);
select @post_id;

call sp_get_friends(1, 10, 0);
