create database quizJSP;
drop database quizJSP;
use quizJSP;

create table usuario(
id int primary key auto_increment,
nome varchar(100));

create table pesquisa(
id_pesquisa int primary key auto_increment,
id_usuario int,
r1 varchar(50),
r2 varchar(50),
r3 varchar(50),
r4 varchar(50),
r5 varchar(50),
r6 varchar(50),
r7 varchar(50),
r8 varchar(50),
FOREIGN KEY (id_usuario) REFERENCES usuario(id));

describe usuario;
select*from usuario;
select*from pesquisa;
describe pesquisa;