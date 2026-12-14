-- Contenido editable del sitio institucional.
create table if not exists public.site_content (
  id bigint generated always as identity primary key,
  section text not null check (section in (
    'home_intro', 'home_stats', 'institution_history', 'founding_board', 'timeline', 'stages',
    'resolutions', 'land_overview', 'boundaries', 'land_history',
    'current_structure', 'business_values', 'about_history', 'mission_vision',
    'impact', 'institutional_values', 'strategic_pillars', 'rights_obligations', 'faq', 'section_headings'
  )),
  title text not null,
  subtitle text,
  body text,
  details text[] not null default '{}',
  image_path text,
  image_alt text,
  sort_order integer not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists site_content_public_order_idx
  on public.site_content (section, is_published, sort_order, id);

alter table public.site_content enable row level security;
create policy "Public reads published site content" on public.site_content
  for select to anon, authenticated using (is_published);
create policy "Admins manage site content" on public.site_content
  for all to authenticated using (public.is_chamber_admin())
  with check (public.is_chamber_admin());

-- Copia inicial editable del contenido que ya estaba en la página.
insert into public.site_content (section, title, subtitle, body, details, sort_order) values
('home_intro','Impulsando el Comercio en La Maná','Facilitamos el crecimiento empresarial a través de networking estratégico, capacitación especializada y representación efectiva del sector comercial.','', '{}',1),
('home_stats','20+','Empresas Registradas','Líderes del mercado','{}',1),
('home_stats','20+','Miembros Activos','Red empresarial','{}',2),
('home_stats','25+','Años de Experiencia','Respaldo y confianza','{}',3),
('institution_history','Acta de fundación','Historia de la Cámara de Comercio','Siendo las veinte y un horas del primero de septiembre de mil novecientos noventa y cuatro en el local comercial “Soraya”, ubicado en las calles Amazonas y 27 de Noviembre, en esta ciudad de La Maná, se reúnen los señores comerciantes del Cantón con el propósito de formar la Cámara de Comercio con la asistencia de 31 ciudadanos.\n\nTomó la palabra el Sr. Gonzalo Zambrano, destacado y claro visionario económico, exponiendo la importancia de impulsar esta práctica como Cámara de Comercio desde nuestros días los primeros pasos.\n\nSeguidamente solicitó la participación de los Sres. Pablo Maldonado y Mario Ortega como vocales principales y la persona de la autoridad en colaboración para el avance institucional con ser nombrados en la reunión designándose como director de Asambleas y secretario Ad-Doc a los señores Arturo Ortega y Mario Zapata respectivamente, firmas facultadas de sus cargos.','{}',1),
('founding_board','Sr. Gonzalo Zambrano','Presidente','','{}',1),
('founding_board','Sr. Luis Ormaza','Vicepresidente','','{}',2),
('founding_board','Sr. Mario Zapata','Secretario','','{}',3),
('founding_board','Sr. Armando Vega','Tesorero','','{}',4),
('timeline','Fundación','1994','El 30 de septiembre de 1994, en el local comercial “Soraya”, nació la Cámara de Comercio de La Maná con 31 ciudadanos fundadores.','{}',1),
('timeline','Primera transformación','2002','Modernización de servicios y organizacional.','{}',2),
('timeline','Expansión regional','2010','Consolidación como referente empresarial en Cotopaxi.','{}',3),
('timeline','Transformación digital','2018','Implementación de tecnologías y servicios en línea.','{}',4),
('stages','Etapa fundacional','1994 - 2000','Bajo la iniciativa del Sr. Gonzalo Zambrano, destacado y claro visionario económico, se reconoció la importancia de impulsar una práctica como Cámara de Comercio.','{"Creación de estatutos","Primera directiva conformada","Establecimiento en local comercial Soraya"}',1),
('stages','Crecimiento estratégico','2000 - 2010','Con la participación de los Sres. Pablo Maldonado y Mario Ortega como vocales principales y la gestión de la directiva, se consolidó la colaboración para el avance institucional.','{"Ampliación de membresía","Programas de capacitación","Representación empresarial en la región"}',2),
('stages','Modernización','2010 - 2020','Siguiendo el espíritu de unidad, optimismo y dedicación para trabajar conjuntamente en beneficio de la Cámara de Comercio.','{"Servicios digitales","Plataformas tecnológicas","Networking empresarial"}',3),
('resolutions','Resoluciones fundacionales','','','{"La Asamblea por unanimidad acordó formar la Cámara de Comercio.","Formar un directorio provisional entre los presentes.","Iniciar los trámites con la ayuda del señor Pablo Maldonado y el señor Mario Ortega."}',1),
('land_overview','Área','663 km²','','{}',1),('land_overview','Ubicación','Occidente de Cotopaxi','','{}',2),
('land_overview','Altura','200 a 1150 m.s.n.m.','','{}',3),('land_overview','Cantonización','19 de mayo de 1986','','{}',4),
('land_overview','Población','42,216 habitantes (2010)','','{}',5),('land_overview','Temperatura','23°C a 35°C','','{}',6),
('boundaries','Norte','','Con la parroquia Alluriquín, cantón Santo Domingo.','{}',1),
('boundaries','Sur','','El río Calope es el accidente geográfico que la separa de la parroquia Moraspungo, cantón Pangua.','{}',2),
('boundaries','Este','','La parroquia La Esperanza del cantón Pujilí y Zumbahua.','{}',3),
('boundaries','Oeste','','El cantón Quinsaloma de la provincia de Los Ríos.','{}',4),
('land_history','Primeros asentamientos (1870)','','Los primeros colonos llegaron a La Maná en 1870, atraídos por la fertilidad de sus tierras. Provenían principalmente de Latacunga, Pujilí y Saquisilí. En 1899, Carlos Lozada Quintana estableció un importante aserradero que impulsó el comercio entre la sierra y la costa.','{}',1),
('land_history','Desarrollo agrícola (1900-1950)','','Durante la primera mitad del siglo XX, La Maná experimentó un significativo crecimiento gracias al cultivo de productos como cacao, café y plátano. La construcción de caminos vecinales facilitó el comercio y atrajo más colonos a la región.','{}',2),
('land_history','Parroquialización (1952)','','El 18 de octubre de 1952, La Maná alcanzó el estatus de parroquia del cantón Pujilí, tras una intensa gestión del primer Comité de Patriotas Pro-Parroquialización formado en 1950. Este hito marcó el inicio de su autonomía administrativa.','{}',3),
('land_history','Proceso de cantonización (1978-1986)','','El proceso de cantonización inició en 1978 con la formación del Comité Pro-Cantonización. Tras años de gestión y con el apoyo de figuras como el Dr. Holger Velasteguí Domínguez, se logró la cantonización el 19 de mayo de 1986.','{}',4),
('land_history','Recursos naturales','','La Maná posee una extraordinaria biodiversidad gracias a su ubicación privilegiada. Sus bosques albergan especies únicas de flora y fauna, mientras que sus suelos fértiles permiten el cultivo de productos como banano, cacao, café, caña de azúcar y cítricos.','{}',5),
('land_history','Desarrollo económico','','El cantón se ha convertido en un importante centro agrícola y comercial de Cotopaxi. Su economía se basa en la agricultura, ganadería y comercio, destacando la producción de banano orgánico para exportación y el turismo ecológico.','{}',6),
('land_history','Estructura política','','Actualmente, La Maná cuenta con tres parroquias urbanas: La Maná, El Carmen y El Triunfo; y dos rurales: Guasaganda y Pucayacu. Esta organización territorial ha permitido una mejor administración y desarrollo de servicios públicos.','{}',7),
('land_history','Patrimonio cultural','','La riqueza cultural de La Maná se refleja en su diversidad étnica, donde conviven pobladores de la sierra y la costa, creando una identidad única. Sus festividades, gastronomía y tradiciones son una mezcla de estas influencias culturales.','{}',8),
('land_history','Potencial turístico','','El cantón ofrece diversos atractivos turísticos, desde cascadas y senderos ecológicos hasta fincas agroturísticas. Las Chorreras del Zapanal, el Complejo Ecológico Las Pirámides y las plantaciones de banano orgánico son destinos destacados.','{}',9),
('current_structure','Gonzalo Llumitaxi','Presidente','Presidente de la Cámara de Comercio La Maná, periodo 1994-1996.','{}',1),
('current_structure','Luis Chanange','Vicepresidente','Vicepresidente de la Cámara de Comercio La Maná, apoya las iniciativas del presidente.','{}',2),
('current_structure','Jaime Zapata','Secretario','Secretario de la Cámara de Comercio La Maná, encargado de la documentación oficial.','{}',3),
('current_structure','Alejandro Iza J.','Tesorero','Tesorero de la Cámara de Comercio La Maná, responsable de las finanzas de la organización.','{}',4),
('business_values','Integridad','Confianza','Mantenemos los más altos estándares éticos en todas nuestras operaciones y relaciones comerciales.','{}',1),
('business_values','Responsabilidad social','Impacto','Nos comprometemos activamente con iniciativas que impulsan el progreso social y económico de nuestra comunidad.','{}',2),
('business_values','Colaboración','Sinergia','Fomentamos un ecosistema de cooperación que potencia el crecimiento mutuo y la innovación colectiva.','{}',3),
('business_values','Innovación','Futuro','Impulsamos constantemente la adopción de tecnologías y prácticas vanguardistas para mantenernos a la vanguardia.','{}',4);

insert into public.site_content (section, title, subtitle, body, details, sort_order) values
('about_history','Nuestra historia','','Fundada el 26 de octubre de 1994, la Cámara de Comercio de La Maná surgió como respuesta a la necesidad de organizar y fortalecer el sector comercial en una época de crecimiento económico para la región. Durante más de 25 años, hemos sido un pilar fundamental en el desarrollo económico local, adaptándonos a los cambios y desafíos del mercado.','{}',1),
('mission_vision','Misión','','Representar, promover y defender los intereses del sector comercial de La Maná, facilitando servicios que impulsen la competitividad empresarial y contribuyan al desarrollo socioeconómico sostenible.','{}',1),
('mission_vision','Visión','','Ser la institución líder en el fortalecimiento del comercio local, reconocida por su excelencia en la representación gremial y por su contribución efectiva al crecimiento económico y social de La Maná.','{}',2),
('impact','20+','Empresas asociadas','Empresas comprometidas con el desarrollo económico.','{}',1),
('impact','25+','Años de trayectoria','Impulsando el comercio y la innovación local.','{}',2),
('impact','20+','Miembros activos','Profesionales comprometidos con el crecimiento regional.','{}',3),
('institutional_values','Integridad','','Actuamos con honestidad, transparencia y ética en todas nuestras actividades.','{"Transparencia en la gestión","Rendición de cuentas","Conducta ética"}',1),
('institutional_values','Compromiso','','Dedicación plena al desarrollo económico de La Maná y sus empresarios.','{"Dedicación al servicio","Responsabilidad social","Mejora continua"}',2),
('institutional_values','Colaboración','','Fomentamos alianzas estratégicas entre empresarios, instituciones y comunidad.','{"Alianzas estratégicas","Trabajo en equipo","Beneficio mutuo"}',3),
('strategic_pillars','Desarrollo empresarial','','Capacitación, asesoramiento y recursos para el crecimiento de negocios locales.','{}',1),
('strategic_pillars','Networking estratégico','','Conexiones empresariales que fortalecen el tejido comercial de La Maná.','{}',2),
('strategic_pillars','Representación comercial','','Defensa de los intereses del sector ante instituciones públicas y privadas.','{}',3),
('rights_obligations','Derechos de los socios','','','{"Elegir y ser elegido para cualquier dignidad.","Usar como referencia a la Cámara de Comercio en papeles comerciales.","Obtener informes y asesoramiento de la Cámara.","Solicitar mediación en reclamos comerciales.","Participar en Asambleas Generales y comisiones.","Utilizar las instalaciones para eventos comerciales (con autorización)."}',1),
('rights_obligations','Obligaciones de los socios','','','{"Pagar las cuotas ordinarias y extraordinarias.","Desempeñar cargos y comisiones con responsabilidad y honestidad.","Suministrar información solicitada por la Cámara.","Asistir a las Asambleas y participar con su voto.","Cumplir con las leyes, estatutos y reglamentos internos."}',2),
('faq','¿Cómo puedo afiliarme a la Cámara?','','Para afiliarte, debes completar el formulario de solicitud disponible en nuestra sección de contacto, adjuntar los documentos requeridos y realizar el pago de la cuota de afiliación.','{}',1),
('faq','¿Cuáles son los beneficios de ser socio?','','Los socios tienen acceso a networking empresarial, capacitaciones exclusivas, representación gremial, asesoría legal y comercial, y promoción de sus negocios a través de nuestros canales.','{}',2),
('faq','¿Con qué frecuencia se realizan las reuniones?','','Las Asambleas Generales ordinarias se realizan anualmente, mientras que las reuniones de directorio son mensuales. También organizamos eventos de networking y capacitación periódicamente.','{}',3),
('faq','¿Qué documentos necesito para afiliarme?','','Necesitarás copia del RUC, cédula de identidad, patente municipal, y completar el formulario de afiliación. Para más detalles, contacta directamente a nuestra oficina.','{}',4);

insert into public.site_content (section, title, subtitle, body, sort_order) values
('section_headings','directory','Directorio empresarial','Conoce a los negocios afiliados a la Cámara de Comercio de La Maná.',1),
('section_headings','home_institution','Nuestra institución','Conoce más sobre nuestra historia, valores y estructura que nos definen como la Cámara de Comercio de La Maná.',2),
('section_headings','home_history','Historia de la Cámara de Comercio','Un viaje de innovación, crecimiento y liderazgo empresarial en La Maná desde 1994.',3),
('section_headings','founding_board','Directiva fundadora','',4),
('section_headings','timeline','Línea de tiempo','',5),('section_headings','stages','Etapas','',6),
('section_headings','resolutions','Resoluciones fundacionales','',7),
('section_headings','lamana','La Maná: una tierra llena de historia','Descubre la rica historia y características de este cantón ubicado en el corazón del Ecuador.',8),
('section_headings','boundaries','Límites actuales','',9),
('section_headings','land_history','Historia y características','',10),
('section_headings','current_structure','Nuestra estructura','Fundada el 26 de octubre de 1994, la Cámara de Comercio La Maná impulsa el desarrollo comercial de nuestra región.',11),
('section_headings','business_values','Nuestros valores empresariales','Principios que impulsan nuestra innovación y guían nuestro compromiso con la excelencia en cada aspecto de nuestro servicio.',12),
('section_headings','mission_vision','Misión y visión','',13),
('section_headings','impact','Nuestro impacto','',14),('section_headings','institutional_values','Valores institucionales','',15),
('section_headings','strategic_pillars','Pilares estratégicos','',16),
('section_headings','rights_obligations','Derechos y obligaciones','',17),
('section_headings','faq','Preguntas frecuentes','',18);
