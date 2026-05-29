# openGauss SQLines Usage Guide

[TOC]

## Introduction to SQLines

SQLines is an open-source software that supports the conversion of SQL syntax between multiple databases. openGauss has modified and adapted this tool by adding the openGauss database option. Currently, SQL syntax conversion from PostgreSQL, MySQL, and Oracle to openGauss is supported.



## How to Obtain and Use

1. Download the code from the community to any location: [openGauss/openGauss -tools-sqlines (gitee.com)](https://gitee.com/opengauss/openGauss-tools-sqlines).

2. Go to the root directory of the code and run the script to compile and install SQLines.

```
[user@openGauss sqlines]$ sh build.sh -i
```

3. SQLines will be installed in the `/bin` folder in the root directory. You can add it to the environment variable for easy use.

```
[user@openGauss sqlines]$ export PATH=$PATH:`pwd`/bin
```

4. Use SQLines.

```
[user@openGauss sqlines]$ sqlines -?
SQLines 3.1.330 - SQL Assessment and Conversion Tool.
Portions Copyright (c) 2020 SQLines.
Portions Copyright (c) 2021 Huawei Technologies Co.,Ltd.
All Rights Reserved.

How to use:
    sqlines -option=value [...n]

Options:
   -s        - Source type
   -t        - Target type
   -in       - List of files (wildcards *.* are allowed)
   -out      - Output directory (the current directory by default)
   -log      - Log file (sqlines.log by default)
   -?        - Print how to use

Example:
Convert script.sql file from Oracle to openGauss
   ./sqlines -s=oracle -t=opengauss -in=script.sql
```

Parameter description:

| Parameter| Value Range                         | Function                          |
| -------- | --------------------------------- | ---------------------------------- |
| **-?**   | -                                 | Help menu                          |
| **-s**   | [ oracle \| mysql \| postgresql ] | Source database                      |
| **-t**   | [ opengauss ]                     | Target database                      |
| **-in**  | FILE_PATH                         | Input file                          |
| **-out** | [ FILE_PATH \| /*  empty */]      | Output file. If this parameter is not specified, the output file is stored in the `in` folder.|
| **-log** | [ FILE_PATH \| /* empty */]       | Output log. If this parameter is not specified, the output log is stored in the current folder.|
|          |                                   |                                    |

 

5. Run the following script to uninstall SQLines:

```
[user@openGauss sqlines]$ sh build.sh -m
```



## PostgreSQL to openGauss

### Deleting IF

```
Create table IF NOT EXISTS tb as select * from basetb;
Create table IF NOT EXISTS tb as execute p1();
Create index IF NOT EXISTS idx on tb(a);
Create sequence IF NOT EXISTS sqc;
Create schema IF NOT EXISTS schm;
```

Many syntaxes in openGauss do not support the IF NOT EXISTS judgment. Therefore, they will be deleted during conversion.

Example: `Create schema IF NOT EXISTS schm;` => `Create schema schm;`



## MySQL to openGauss

### Data Type

| MySQL Data Type| openGauss Data Type| Remarks|
| -------------- | ------------------ | -------- |
| TINYINT        | SMALLINT           |          |
| MEDIUMINT      | INT                |          |
| DOUBLE         | DOUBLE PRECISION   |          |
| FLOAT          | DOUBLE PRECISION   |          |
| DATETIME       | TIMESTAMP          |          |
| TINYBLOB       | BYTEA              |          |
| BLOB           | BYTEA              |          |
| MEDIUNBLOB     | BYTEA              |          |
| LONGBLOB       | BYTEA              |          |
| TINYTEXT       | TEXT               |          |
| MEDIUMTEXT     | TEXT               |          |
| LONGTEXT       | TEXT               |          |
| BINARY         | BYTEA              |          |
| VARBINARY      | BYTEA              |          |

 Many data types in MySQL are different from those in openGauss. Data types in tables can be converted to openGauss data types.



### CREATE TABLE

### Deleting IF

```
CREATE [TEMPORARY] TABLE [IF NOT EXISTS] tbl_name select_statement
```

For the CREATE TABLE AS statement, openGauss does not support the IF NOT EXISTS judgment. Therefore, the IF judgment is deleted.

 

#### Column Constraints

```
Syntax: column_definition:
  		col_name type [NOT NULL | NULL] [DEFAULT default_value] [AUTO_INCREMENT] [UNIQUE [KEY] | [PRIMARY] KEY] [COMMENT 'string'] [reference_definition]

Example:
The segment within the parentheses of Create table tb(a int NOT NULL, b text PRIMARY KEY, c int AUTO_INCREMENT...) can specify many attributes and constraints, such as NOT NULL, for during the creation of a table definition column.
```

 The conversion is as follows:

`AUTO_INCREMENT`: Add a statement for creating a sequence and convert `auto_increment` to `default nextval(seq)`.

`COMMENT 'string'`: deleted

  

#### Table Attribute

```
table_option:
  {ENGINE|TYPE} = engine_name
 | AUTO_INCREMENT = value
 | AVG_ROW_LENGTH = value
 | [DEFAULT] CHARACTER SET charset_name [COLLATE collation_name]
 | CHECKSUM = {0 | 1}
 | COMMENT = 'string'
 | CONNECTION = 'connect_string'
 | MAX_ROWS = value
 | MIN_ROWS = value
 | PACK_KEYS = {0 | 1 | DEFAULT}
 | PASSWORD = 'string'
 | DELAY_KEY_WRITE = {0 | 1}
 | ROW_FORMAT = {DEFAULT|DYNAMIC|FIXED|COMPRESSED|REDUNDANT|COMPACT}
 | UNION = (tbl_name[, tbl_name]...)
 | INSERT_METHOD = { NO | FIRST | LAST }
 | DATA DIRECTORY = 'absolute path to directory'
 | INDEX DIRECTORY = 'absolute path to directory'

Example:
MAX_ROWS, etc. in Create table tb(a int) MAX_ROWS = 1000, CHECNSUM = 1, ……;
```

 openGauss does not support the addition of these syntaxes to specify some attributes. All these syntaxes are deleted during conversion.

  

### CREATE DATABASE

```
CREATE DATABASE [IF NOT EXISTS] db_name
    [create_specification [, create_specification] ...]
 
create_specification:
    [DEFAULT] CHARACTER SET charset_name
  | [DEFAULT] COLLATE = collation_name
```

1. The openGauss syntax does not support the if judgment, which will be deleted during conversion.

2. Discrepancies exist between openGauss and MySQL regarding creation parameters. The behavior is as follows:

 	**[DEFAULT] CHARACTER SET *charset_name***: deleted

​	 **[DEFAULT] COLLATE =  COLLATE = *collation_name***: Convert COLLATE to LC_COLLATE.

 

### CREATE FUNCTION/PROCDURE

If OR REPLACE does not exist, it is automatically added.

Wrap the function body following the AS keyword with $$.

The language attribute is automatically added or changed to language plpgsql.

SQL%NOTFOUND  =>  NOT FOUND

SQL%FOUND  =>  FOUND

SQL%ROWCOUNT  =>  V_SQLROWCOUNT

 

### CREATE INDEX

```
CREATE [UNIQUE | FULLTEXT | SPATIAL] INDEX index_name
    [USING index_type]
    ON tbl_name (index_col_name,...)
 
index_col_name:
    col_name [(length)] [ASC | DESC]
```

 openGauss does not support FULLTEXT or SPATIAL indexes. Therefore, if there are such indexes, the two keywords will be deleted during conversion.

 

### CREATE SCHEMA

```
CREATE SCHEMA [IF NOT EXISTS] db_name
[create_specification [, create_specification] ...]
 
create_specification:
    [DEFAULT] CHARACTER SET charset_name
  | [DEFAULT] COLLATE collation_name
```

1. The openGauss syntax does not support the if judgment, which will be deleted during conversion.

2. Discrepancies exist between openGauss and MySQL regarding creation parameters. The behavior is as follows:

​	`[DEFAULT] CHARACTER SET charset_name`: Commented out.

​	`[DEFAULT] COLLATE  COLLATE collation_name`: converts the COLLATE keyword to LC_COLLATE.

  

### ALTER TABLE

```
ALTER [IGNORE] TABLE tbl_name alter_specification [, alter_specification] ...
 
alter_specification:
    ADD [COLUMN] column_definition [FIRST | AFTER col_name ]
......
```

1. openGauss does not support the ignore option, which will be deleted during conversion.

 2. When ADD COLUMN is used, openGauss does not support the use of first or after to specify the column position and will delete it.

  

### DROP INDEX

```
DROP INDEX index_name ON tbl_name
```

openGauss does not support the ON clause, for example, drop index idxa on tba. The ON clause will be deleted during conversion.

 

### INSERT

```
INSERT [LOW_PRIORITY | DELAYED | HIGH_PRIORITY] [IGNORE]
    [INTO] tbl_name [(col_name,...)]     
    VALUES ({expr | DEFAULT},...),(...),...
    [ ON DUPLICATE KEY UPDATE col_name=expr, ... ]
```

 The INSERT statement of openGauss does not support options such as `LOW_PRIORITY / DELAYED / HIGH_PROPRITY / IGNORE`. These options will be directly deleted during conversion.

 

### UPDATE

```
UPDATE [LOW_PRIORITY] [IGNORE] tbl_name
    SET col_name1=expr1 [, col_name2=expr2 ...]
    [WHERE where_definition]
    [ORDER BY ...]
    [LIMIT row_count]
```

 openGauss does not support the ` LOW_PRIORITY \ IGNORE` option, which will be directly deleted during conversion.

 

### DELETE

```
single delete:
DELETE [LOW_PRIORITY] [QUICK] [IGNORE] FROM tbl_name
    [WHERE where_definition]
    [ORDER BY ...]
[LIMIT row_count]
 
muilty-delete:
DELETE [LOW_PRIORITY] [QUICK] [IGNORE]
    FROM tbl_name[.*] [, tbl_name[.*] ...]
    USING table_references
    [WHERE where_definition]
 
```

 openGauss does not support the ` LOW_PRIORITY \ QUICK \ IGNORE ` option, which will be directly deleted during conversion.

  

### SELECT

```
SELECT
[ALL | DISTINCT | DISTINCTROW ] [HIGH_PRIORITY] [STRAIGHT_JOIN] [SQL_SMALL_RESULT] [SQL_BIG_RESULT] [SQL_BUFFER_RESULT] [SQL_CACHE | SQL_NO_CACHE] [SQL_CALC_FOUND_ROWS]
select_expr, ...
[INTO OUTFILE 'file_name' export_options | INTO DUMPFILE 'file_name']
[FROM table_references]
[WHERE where_definition]
[GROUP BY {col_name | expr | position} [ASC | DESC], ... [WITH ROLLUP]]
[HAVING where_definition]
[ORDER BY {col_name | expr | position}  [ASC | DESC] , ...]
[LIMIT {[offset,] row_count | row_count OFFSET offset}]
[FOR UPDATE | LOCK IN SHARE MODE]]
```

openGauss does not support the DISTINCTROW keyword, which will be deleted during conversion.

openGauss does not support the following keywords: [HIGH_PRIORITY] [STRAIGHT_JOIN] [SQL_SMALL_RESULT] [SQL_BIG_RESULT] [SQL_BUFFER_RESULT] [SQL_CACHE | SQL_NO_CACHE] [SQL_CALC_FOUND_ROWS], which will be deleted during conversion.

  

### RENAME

```
RENAME TABLE tbl_name TO new_tbl_name;
```

 The rename syntax can be converted to the alter table rename syntax.

​     For example, RENAME TABLE tba TO tbb; is converted to ALTER TABLE tba RENAME TO tbb;





## Oracle to openGauss

### Data Type

| **ORACLE**                     | **openGauss**             | Remarks|
| ------------------------------ | ------------------------- | ---- |
| BINARY_FLOAT                   | REAL                      |      |
| BINARY_DOUBLE                  | DOUBLE PRECISION          |      |
| BLOB                           | BYTEA                     |      |
| CLOB                           | TEXT                      |      |
| DATE                           | TIMESTAMP                 |      |
| FLOAT                          | DOUBLE PRECISION          |      |
| INTERVAL  YEAR(4) TO MONTH     | INTERVAL YEAR TO  MONTH   |      |
| INTERVAL  DAY(4) TO SECOND(8)  | INTERVAL DAY TO SECOND(8) |      |
| TIMESTAMP WITH LOCAL TIME ZONE | TIMESTAMP WITH TIME ZONE  |      |
| LONG                           | TEXT                      |      |
| LONG RAW                       | BYTEA                     |      |
| NCHAR(8)                       | CHAR(8)                   |      |
| NCHAR VARYING(7)               | VARCHAR(7)                |      |
| NCLOB                          | TEXT                      |      |
| NUMBER(8)                      | INT                       |      |
| NUMBER(1,0)                    | SMALLINT                  |      |
| NUMBER(4,0)                    | SMALLINT                  |      |
| NUMBER(8,0)                    | INT                       |      |
| NUMBER(12,0)                   | BIGINT                    |      |
| NUMBER(20,0)                   | DECIMAL(20,0)             |      |
| NUMBER(10,2)                   | DECIMAL(10,2)             |      |
| NUMBER                         | DOUBLE PRECISION          |      |
| NUMBER(\*)                     | DOUBLE PRECISION          |      |
| NVARCHAR2(12)                  | VARCHAR(12)               |      |
| RAW(8)                         | BYTEA                     |      |
| REAL                           | DOUBLE PRECISION          |      |
| SMALLINT                       | DECIMAL(38)               |      |
| UROWID(16)                     | VARCHAR(16)               |      |
| VARCHAR2(18)                   | VARCHAR(18)               |      |
| BFILE                          | VARCHAR(255)              |      |
| ROWID                          | CHAR(10)                  |      |
| SYS_REFCURSOR                  | REFCURSOR                 |      |
| XMLTYPE                        | XML                       |      |

 

### CREATE FUNCTION/PROCDURE

If there is no OR REPLACE, it will be automatically added.

The $$ symbol is automatically added before and after the function body following AS.

The language attribute of the function is automatically changed or added to language plpgsql.

The RETURN keyword of the function is converted to RETURNS.

DBMS_OUTPUT.PUT_LINE('err');    =>    RAISE NOTICE '%','err';

The operator => used for calling and passing parameters is converted to :=.

EXISTS IF NOT FOUND => EXISTS

SQL%NOTFOUND  =>  NOT FOUND

SQL%FOUND  =>  FOUND

SQL%ROWCOUNT  =>  V_SQLROWCOUNT

SYS_REFCURSOR   =>   REFCURSOR



### CREATE TABLE

```
CREATE [ GLOBAL TEMPORARY | SHARDED | DUPLICATED ] TABLE
  [ schema. ] table
  [ SHARING = { METADATA | DATA | EXTENDED DATA | NONE } ]
  { relational_table | object_table | XMLType_table }
  [ PARENT [ schema. ] table ] ;
```

openGauss does not have SHARDED or DUPLICATED tables. These keywords will be deleted during conversion.

openGauss does not have the SHARING parameter. This parameter will be deleted during conversion.

All the following storage parameters will be deleted: SEGMENT, PCTFREE, PCTUSED, INITRANS, MAXTRANS, COMPRESS, NOCOMPRESS, NOCACHE, LOGGING, NOLOGGING, NOPARALLEL, PARALLEL, NOMONITORING, TABLESPACE , STORAGE, LOB, COMPUTE, ENABLE and REVERSE.





 ### CREATE VIEW

```
CREATE [OR REPLACE]
  [[NO] FORCE] [ EDITIONING | EDITIONABLE [ EDITIONING ] | NONEDITIONABLE ]
VIEW [schema.] view
  [ SHARING = { METADATA | DATA | EXTENDED DATA | NONE } ]
  [ ( { alias [ VISIBLE | INVISIBLE ] [ inline_constraint... ]
      | out_of_line_constraint
      }
        [, { alias [ VISIBLE | INVISIBLE ] [ inline_constraint...]
           | out_of_line_constraint
           }
        ]
    )
  | object_view_clause
  | XMLType_view_clause
  ]
  [ DEFAULT COLLATION collation_name ]
  [ BEQUEATH { CURRENT_USER | DEFINER } ]
AS subquery [ subquery_restriction_clause ]
  [ CONTAINER_MAP | CONTAINERS_DEFAULT ] ;
```

The parameters between the `CREATE OR REPLACE` and `VIEW` keywords, such as `[[NO] FORCE] [ EDITIONING | EDITIONABLE [ EDITIONING ] | NONEDITIONABLE ]` will be deleted during the conversion.

`[ SHARING = { METADATA | DATA | EXTENDED DATA | NONE } ]` will be deleted during the conversion.



### CREATE SEQUENCE

```
CREATE SEQUENCE [ schema. ] sequence
  [ SHARING = { METADATA | DATA | NONE } ]
  [ { INCREMENT BY | START WITH } integer
  	| { MAXVALUE integer | NOMAXVALUE }
  	| { MINVALUE integer | NOMINVALUE }
 	| { CYCLE | NOCYCLE }
  	| { CACHE integer | NOCACHE }
  	| { ORDER | NOORDER }
  	| { KEEP | NOKEEP }
  	| { SESSION | GLOBAL }
  ]...
;
```

openGauss does not support `[ SHARING = { METADATA | DATA | NONE } ]`, which will be deleted during conversion.

openGauss does not support the ` NOCACHE, ORDER NOORDER, KEEP, NOKEEP, SESSION, or GLOBAL `, which will be deleted during conversion.



 ### ALTER INDEX

```
ALTER INDEX [ schema. ]index
  { { deallocate_unused_clause
    	| allocate_extent_clause
    	| shrink_clause
    	| parallel_clause
    	| physical_attributes_clause
    	| logging_clause
    	| partial_index_clause
    } ...
  	| rebuild_clause [ { DEFERRED | IMMEDIATE } INVALIDATION]
  	| PARAMETERS ( 'ODCI_parameters' )
  	| COMPILE
  	| { ENABLE | DISABLE }
  	| UNUSABLE [ ONLINE ] [ { DEFERRED | IMMEDIATE } INVALIDATION ]
  	| VISIBLE | INVISIBLE
  	| RENAME TO new_name
  	| COALESCE [ CLEANUP ] [ parallel_clause ]
  	| { MONITORING | NOMONITORING } USAGE
  	| UPDATE BLOCK REFERENCES
  	| alter_index_partitioning
  }
  ;
```

The three parameters of rebuild_clause will be deleted during conversion.

​     Example: ` alter index idx rebuild immediate invalidation; => alter index idx rebuild; `

ENABLE/VISABLE can be changed to `REBUILD`.

​     Example: `alter index idx enable; => alter index idx rebuild;`

DISABLE/INVLSIBLE can be changed to UNUSABLE.

​     Example: `alter index idx disable => alter index idx unusable;`

UNUSABLE in openGauss does not have parameters and will be deleted during conversion.

​     Example: `alter index idx ununsable online; => alter index idx ununsable;`

 

### ALTER SEQUENCE

```
ALTER SEQUENCE [ schema. ] sequence
  { INCREMENT BY integer
  | { MAXVALUE integer | NOMAXVALUE }
  | { MINVALUE integer | NOMINVALUE }
  | { CYCLE | NOCYCLE }
  | { CACHE integer | NOCACHE }
  | { ORDER | NOORDER }
  | { KEEP | NOKEEP }
  | { SESSION | GLOBAL }
  } ...
;
```

openGauss does not support the following keywords: ` { MINVALUE integer | NOMINVALUE }`, `{ CYCLE | NOCYCLE }`, `NOCACHE`, `{ ORDER | NOORDER }`, `{ KEEP | NOKEEP }` and `{ SESSION | GLOBAL }` parameters, which will be deleted during conversion.



### DROP INDEX

```
DROP INDEX [ schema. ] index [ ONLINE ] [ FORCE ] [ { DEFERRED | IMMEDIATE } INVALIDATION ];
```

openGauss supports only DROP INDEX name. The following parameters ONLINE \ FORCE \ DEFERRED \ IMMEDIATE \ INVALIDATION will be deleted during conversion.



### DROP MATERIALIZED VIEW

```
DROP MATERIALIZED VIEW [ schema. ] materialized_view
   [ PRESERVE TABLE ] ;
```

openGauss does not support additional parameters. The preserve table parameter will be deleted.

 

### DROP TABLE

```
DROP TABLE [ schema. ] table [ CASCADE CONSTRAINTS ] [ PURGE ] ;
```

 The cascade constraints and purge parameters will be deleted.

  

### DROP TABLESPACE

```
DROP TABLESPACE tablespace
  [ { DROP | KEEP } QUOTA ]
  [ INCLUDING CONTENTS [ { AND | KEEP } DATAFILES ] [ CASCADE CONSTRAINTS ] ]
  ;
```

openGauss supports only DROP TABLESPACE tablespace.

All option parameters will be deleted.

 

### DROP TYPE

```
DROP TYPE [ schema. ] type_name [ FORCE | VALIDATE ] ;
```

openGauss does not support the FORCE \ VALIDATE parameter, which will be deleted during conversion.

  

### DROP VIEW

```
DROP VIEW [ schema. ] view [ CASCADE CONSTRAINTS ] ;
```

 Only the CASCADE parameter is retained.

  

### ANALYZE 

```
ANALYZE
  { { TABLE [ schema. ] table
    | INDEX [ schema. ] index
    } [ partition_extension_clause ]
  | CLUSTER [ schema. ] cluster
  }
  { validation_clauses
  | LIST CHAINED ROWS [ into_clause ]
  | DELETE [ SYSTEM ] STATISTICS
  } ;
```

openGauss does not support the TABLE or INDEX keyword following ANALYZE. These keywords will be deleted during conversion.

 

### SELECT

```
  [ with_clause ]
SELECT [ hint ] [ { { DISTINCT | UNIQUE } | ALL } ] select_list
FROM { table_reference | join_clause | ( join_clause ) }
         [ , { table_reference | join_clause | (join_clause) } ] ...
  [ where_clause ]
  [ hierarchical_query_clause ]
  [ group_by_clause ]
  [ model_clause ]
```

  

In some cases, Oracle requires FROM DUAL, which is not required in our system and will be deleted during conversion.

​    Example: `select 1 from dual; => select 1;`

 

The keyword UNIQUE is not supported and will be converted to DISTINCT.

​     Example: `select unique * from tb; => select distinct * from tb;`

 

### EXECUTE

```
EXECUTE IMMEDIATE function();
```

The IMMEDIATE parameter is not supported and will be deleted.



### GRANT

```
GRANT USAGE ON LANGUAGE SPL TO ...
```

In openGauss, it is called plpgsql, which converts the SPL keyword to PLPGSQL.

 

### REVOKE

```
REVOKE USAGE ON LANGUAGE SPL FROM ...
```

In openGauss, it is called plpgsql, which converts the SPL keyword to PLPGSQL.

 

### RENAME

```
RENAME old_name TO new_name ;
```

Rename can be changed to alter table rename.

​     Example: `rename oldname to newname; => alter table oldname rename to newname;`

 

### TRUNCATE

```
TRUNCATE TABLE [schema.] table
  [ {PRESERVE | PURGE} MATERIALIZED VIEW LOG ]
  [ {DROP [ ALL ] | REUSE} STORAGE ] [ CASCADE ] ;
```

During conversion, only truncate table name cascade is retained. Others are deleted.



 

## Function Conversion

 Some system functions and parameterless functions are different, but their semantics are basically the same. Therefore, some mappings can be supported.

| **Source**                | **openGauss**            | Remarks|
| ------------------------- | ------------------------ | ---- |
| Charindex (str1, str2) | Position(str1 in  str2)  |      |
| CURRENT DATE              | CURRENT_DATE             |      |
| CURRENT  TIMESTAMP        | CURRENT_TIMESTAMP        |      |
| Convert(varchar,  source) | To_char(source)          |      |
| USER                      | CURRENT_USER             |      |
| Getdate()                 | Now()                    |      |
| ISNULL(expr,  replace)    | COALESCE(expr,  replace) |      |
| NVL(expr,  expr)          | COALESCE(expr, expr)     |      |
| SYSDATE()                 | CURRENT_TIMESTAMP()      |      |
| SYSTIMESTAMP              | CURRENT_TIMESTAMP        |      |
