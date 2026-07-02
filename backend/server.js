const express = require('express');
const cors = require('cors');
const app = express();
const port = 8080;

// Middleware
app.use(cors({
  origin: '*',
  methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));
app.use(express.json());

// Data dummy
const users = [];
let userId = 1;
let eventId = 1;
let orderId = 1;
let ticketId = 1;

// ============ HEALTH ============
app.get('/health', (req, res) => {
  res.json({
    data: { status: 'ok' },
    message: 'success'
  });
});

// ============ AUTH ============
app.post('/api/v1/auth/register', (req, res) => {
  const { name, email, password } = req.body;
  
  if (!name || !email || !password) {
    return res.status(422).json({
      message: 'validation failed',
      errors: {
        name: ['Nama wajib diisi'],
        email: ['Email wajib diisi'],
        password: ['Password wajib diisi']
      }
    });
  }
  
  if (users.find(u => u.email === email)) {
    return res.status(409).json({ message: 'Email sudah terdaftar' });
  }
  
  const user = {
    id: userId++,
    name,
    email,
    created_at: new Date().toISOString(),
    updated_at: new Date().toISOString()
  };
  
  users.push(user);
  
  res.status(201).json({
    data: {
      access_token: 'fake-jwt-token-' + Date.now(),
      token_type: 'Bearer',
      expires_in: 86400,
      user
    },
    message: 'success'
  });
});

app.post('/api/v1/auth/login', (req, res) => {
  const { email, password } = req.body;
  
  const user = users.find(u => u.email === email);
  
  if (!user) {
    return res.status(401).json({ message: 'Email atau password salah' });
  }
  
  res.json({
    data: {
      access_token: 'fake-jwt-token-' + Date.now(),
      token_type: 'Bearer',
      expires_in: 86400,
      user
    },
    message: 'success'
  });
});

app.post('/api/v1/auth/logout', (req, res) => {
  res.json({
    data: null,
    message: 'success'
  });
});

// ============ PROFILE ============
app.get('/api/v1/me', (req, res) => {
  const token = req.headers.authorization?.replace('Bearer ', '');
  if (!token) {
    return res.status(401).json({ message: 'Unauthorized' });
  }
  
  if (users.length === 0) {
    return res.status(404).json({ message: 'User not found' });
  }
  
  res.json({
    data: users[0],
    message: 'success'
  });
});

app.patch('/api/v1/me', (req, res) => {
  const { name } = req.body;
  const token = req.headers.authorization?.replace('Bearer ', '');
  
  if (!token) {
    return res.status(401).json({ message: 'Unauthorized' });
  }
  
  if (users.length === 0) {
    return res.status(404).json({ message: 'User not found' });
  }
  
  users[0].name = name;
  users[0].updated_at = new Date().toISOString();
  
  res.json({
    data: users[0],
    message: 'success'
  });
});

// ============ CATEGORIES ============
app.get('/api/v1/categories', (req, res) => {
  const categories = [
    { id: 1, name: 'Konser', slug: 'konser', created_at: new Date().toISOString(), updated_at: new Date().toISOString() },
    { id: 2, name: 'Seminar', slug: 'seminar', created_at: new Date().toISOString(), updated_at: new Date().toISOString() },
    { id: 3, name: 'Workshop', slug: 'workshop', created_at: new Date().toISOString(), updated_at: new Date().toISOString() },
    { id: 4, name: 'Festival', slug: 'festival', created_at: new Date().toISOString(), updated_at: new Date().toISOString() },
    { id: 5, name: 'Olahraga', slug: 'olahraga', created_at: new Date().toISOString(), updated_at: new Date().toISOString() }
  ];
  
  res.json({
    data: categories,
    message: 'success'
  });
});

// ============ EVENTS ============
const events = [
  {
    id: eventId++,
    title: 'Konser Ambyar Festival 2026',
    slug: 'konser-ambyar-festival-2026',
    description: 'Konser musik terbesar tahun ini dengan pengisi acara dari seluruh Indonesia. Hadirkan bintang-bintang papan atas dan pengalaman musik yang tak terlupakan!',
    poster_url: 'https://images.unsplash.com/photo-1540039155733-5bb30b53aa14?w=400&h=300&fit=crop',
    category: { id: 1, name: 'Konser' },
    venue: { id: 1, name: 'Gelora Bung Karno', address: 'Jl. Stadion No. 1, Senayan', city: 'Jakarta' },
    event_at: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString(),
    sales_start_at: new Date().toISOString(),
    sales_end_at: new Date(Date.now() + 6 * 24 * 60 * 60 * 1000).toISOString(),
    status: 'published',
    is_available: true,
    min_price: 150000,
    ticket_types: [
      { id: 1, name: 'VIP', price: 500000, quota: 100, sold_quantity: 0, remaining_quantity: 100 },
      { id: 2, name: 'Reguler', price: 150000, quota: 500, sold_quantity: 0, remaining_quantity: 500 },
      { id: 3, name: 'Festival', price: 250000, quota: 300, sold_quantity: 0, remaining_quantity: 300 }
    ]
  },
  {
    id: eventId++,
    title: 'Seminar AI & Machine Learning 2026',
    slug: 'seminar-ai-ml-2026',
    description: 'Seminar internasional tentang kecerdasan buatan dan machine learning. Dibawakan oleh para ahli dari berbagai universitas ternama dan perusahaan teknologi.',
    poster_url: 'https://images.unsplash.com/photo-1591115765373-5207764f72e7?w=400&h=300&fit=crop',
    category: { id: 2, name: 'Seminar' },
    venue: { id: 2, name: 'Hotel Indonesia', address: 'Jl. MH Thamrin No. 1', city: 'Jakarta' },
    event_at: new Date(Date.now() + 14 * 24 * 60 * 60 * 1000).toISOString(),
    sales_start_at: new Date().toISOString(),
    sales_end_at: new Date(Date.now() + 13 * 24 * 60 * 60 * 1000).toISOString(),
    status: 'published',
    is_available: true,
    min_price: 750000,
    ticket_types: [
      { id: 4, name: 'Early Bird', price: 750000, quota: 50, sold_quantity: 0, remaining_quantity: 50 },
      { id: 5, name: 'Regular', price: 1000000, quota: 100, sold_quantity: 0, remaining_quantity: 100 },
      { id: 6, name: 'VIP', price: 1500000, quota: 25, sold_quantity: 0, remaining_quantity: 25 }
    ]
  },
  {
    id: eventId++,
    title: 'Workshop UI/UX Design Professional',
    slug: 'workshop-uiux-design-professional',
    description: 'Workshop intensif 3 hari tentang UI/UX design untuk pemula hingga mahir. Termasuk hands-on project dan portfolio building.',
    poster_url: 'https://images.unsplash.com/photo-1558403194-611308249627?w=400&h=300&fit=crop',
    category: { id: 3, name: 'Workshop' },
    venue: { id: 3, name: 'Co-working Space', address: 'Jl. Sudirman No. 10', city: 'Bandung' },
    event_at: new Date(Date.now() + 21 * 24 * 60 * 60 * 1000).toISOString(),
    sales_start_at: new Date().toISOString(),
    sales_end_at: new Date(Date.now() + 20 * 24 * 60 * 60 * 1000).toISOString(),
    status: 'published',
    is_available: true,
    min_price: 500000,
    ticket_types: [
      { id: 7, name: 'Basic', price: 500000, quota: 30, sold_quantity: 0, remaining_quantity: 30 },
      { id: 8, name: 'Premium', price: 800000, quota: 20, sold_quantity: 0, remaining_quantity: 20 }
    ]
  },
  {
    id: eventId++,
    title: 'Festival Kuliner Nusantara',
    slug: 'festival-kuliner-nusantara',
    description: 'Festival kuliner terbesar yang menampilkan berbagai makanan khas dari seluruh Indonesia. Ada demo masak, lomba, dan bazaar makanan.',
    poster_url: 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=400&h=300&fit=crop',
    category: { id: 4, name: 'Festival' },
    venue: { id: 4, name: 'JIExpo Kemayoran', address: 'Jl. Benyamin Suaeb, Kemayoran', city: 'Jakarta' },
    event_at: new Date(Date.now() + 28 * 24 * 60 * 60 * 1000).toISOString(),
    sales_start_at: new Date().toISOString(),
    sales_end_at: new Date(Date.now() + 27 * 24 * 60 * 60 * 1000).toISOString(),
    status: 'published',
    is_available: true,
    min_price: 100000,
    ticket_types: [
      { id: 9, name: 'Reguler', price: 100000, quota: 500, sold_quantity: 0, remaining_quantity: 500 },
      { id: 10, name: 'VIP', price: 250000, quota: 100, sold_quantity: 0, remaining_quantity: 100 }
    ]
  },
  {
    id: eventId++,
    title: 'Turnamen Basket Jakarta Open',
    slug: 'turnamen-basket-jakarta-open',
    description: 'Turnamen basket antar klub se-Jabodetabek. Hadiah total puluhan juta rupiah dan kesempatan bertemu dengan pemain nasional.',
    poster_url: 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=400&h=300&fit=crop',
    category: { id: 5, name: 'Olahraga' },
    venue: { id: 5, name: 'GOR Bulungan', address: 'Jl. Bulungan No. 1, Kebayoran Baru', city: 'Jakarta' },
    event_at: new Date(Date.now() + 35 * 24 * 60 * 60 * 1000).toISOString(),
    sales_start_at: new Date().toISOString(),
    sales_end_at: new Date(Date.now() + 34 * 24 * 60 * 60 * 1000).toISOString(),
    status: 'published',
    is_available: true,
    min_price: 75000,
    ticket_types: [
      { id: 11, name: 'Reguler', price: 75000, quota: 200, sold_quantity: 0, remaining_quantity: 200 },
      { id: 12, name: 'VIP', price: 150000, quota: 50, sold_quantity: 0, remaining_quantity: 50 }
    ]
  },
  {
    id: eventId++,
    title: 'Webinar Digital Marketing 2026',
    slug: 'webinar-digital-marketing-2026',
    description: 'Webinar online tentang strategi digital marketing terkini. Cocok untuk pemula hingga profesional yang ingin meningkatkan skill marketing.',
    poster_url: 'https://guruinovatif.s3.ap-southeast-1.amazonaws.com/3503/5336306.jpg',
    category: { id: 2, name: 'Seminar' },
    venue: { id: 6, name: 'Online Event', address: 'Zoom Meeting', city: 'Online' },
    event_at: new Date(Date.now() + 10 * 24 * 60 * 60 * 1000).toISOString(),
    sales_start_at: new Date().toISOString(),
    sales_end_at: new Date(Date.now() + 9 * 24 * 60 * 60 * 1000).toISOString(),
    status: 'published',
    is_available: true,
    min_price: 150000,
    ticket_types: [
      { id: 13, name: 'Reguler', price: 150000, quota: 100, sold_quantity: 0, remaining_quantity: 100 },
      { id: 14, name: 'Premium + Sertifikat', price: 250000, quota: 50, sold_quantity: 0, remaining_quantity: 50 }
    ]
  }
];

app.get('/api/v1/events', (req, res) => {
  const { page = 1, per_page = 10, search, category_id, city, sort } = req.query;
  
  let filtered = [...events];
  
  if (search) {
    filtered = filtered.filter(e => 
      e.title.toLowerCase().includes(search.toLowerCase()) ||
      e.description?.toLowerCase().includes(search.toLowerCase())
    );
  }
  
  if (category_id) {
    filtered = filtered.filter(e => e.category.id === parseInt(category_id));
  }
  
  if (city) {
    filtered = filtered.filter(e => 
      e.venue.city.toLowerCase().includes(city.toLowerCase())
    );
  }
  
  if (sort) {
    switch(sort) {
      case 'event_at_asc':
        filtered.sort((a, b) => new Date(a.event_at) - new Date(b.event_at));
        break;
      case 'event_at_desc':
        filtered.sort((a, b) => new Date(b.event_at) - new Date(a.event_at));
        break;
      case 'price_asc':
        filtered.sort((a, b) => (a.min_price || 0) - (b.min_price || 0));
        break;
      case 'price_desc':
        filtered.sort((a, b) => (b.min_price || 0) - (a.min_price || 0));
        break;
      default:
        break;
    }
  }
  
  const start = (parseInt(page) - 1) * parseInt(per_page);
  const end = start + parseInt(per_page);
  const paginated = filtered.slice(start, end);
  
  res.json({
    data: paginated,
    meta: {
      page: parseInt(page),
      per_page: parseInt(per_page),
      total: filtered.length,
      total_pages: Math.ceil(filtered.length / per_page)
    },
    message: 'success'
  });
});

app.get('/api/v1/events/:id', (req, res) => {
  const id = parseInt(req.params.id);
  const event = events.find(e => e.id === id);
  
  if (!event) {
    return res.status(404).json({ message: 'Event not found' });
  }
  
  res.json({
    data: event,
    message: 'success'
  });
});

// ============ ORDERS ============
const orders = [];

app.post('/api/v1/orders', (req, res) => {
  const { ticket_type_id, quantity } = req.body;
  const token = req.headers.authorization?.replace('Bearer ', '');
  
  if (!token) {
    return res.status(401).json({ message: 'Unauthorized' });
  }
  
  if (!ticket_type_id || !quantity) {
    return res.status(422).json({ 
      message: 'validation failed',
      errors: {
        ticket_type_id: ['Tipe tiket wajib dipilih'],
        quantity: ['Jumlah tiket wajib diisi']
      }
    });
  }
  
  let event = null;
  let ticketType = null;
  let price = 0;
  let eventTitle = '';
  
  for (const e of events) {
    const found = e.ticket_types.find(t => t.id === ticket_type_id);
    if (found) {
      event = e;
      ticketType = found;
      price = found.price;
      eventTitle = e.title;
      break;
    }
  }
  
  if (!event || !ticketType) {
    return res.status(404).json({ message: 'Ticket type not found' });
  }
  
  if (ticketType.remaining_quantity < quantity) {
    return res.status(409).json({ message: 'Stok tidak mencukupi' });
  }
  
  ticketType.remaining_quantity -= quantity;
  ticketType.sold_quantity += quantity;
  
  const order = {
    id: orderId++,
    order_code: `ORD-${new Date().toISOString().slice(0,10).replace(/-/g,'')}-${String(orderId).padStart(6, '0')}`,
    status: 'pending',
    total_amount: price * quantity,
    expired_at: new Date(Date.now() + 15 * 60 * 1000).toISOString(),
    paid_at: null,
    cancelled_at: null,
    created_at: new Date().toISOString(),
    items: [{
      id: orderId,
      ticket_type_id: ticket_type_id,
      ticket_type_name: ticketType.name,
      event_title: eventTitle,
      quantity: quantity,
      price_per_ticket: price,
      subtotal: price * quantity
    }]
  };
  
  orders.push(order);
  
  res.status(201).json({
    data: order,
    message: 'success'
  });
});

app.get('/api/v1/orders', (req, res) => {
  const token = req.headers.authorization?.replace('Bearer ', '');
  
  if (!token) {
    return res.status(401).json({ message: 'Unauthorized' });
  }
  
  const { page = 1, per_page = 10 } = req.query;
  const start = (parseInt(page) - 1) * parseInt(per_page);
  const end = start + parseInt(per_page);
  const paginated = orders.slice(start, end);
  
  res.json({
    data: paginated,
    meta: {
      page: parseInt(page),
      per_page: parseInt(per_page),
      total: orders.length,
      total_pages: Math.ceil(orders.length / per_page)
    },
    message: 'success'
  });
});

app.get('/api/v1/orders/:id', (req, res) => {
  const id = parseInt(req.params.id);
  const token = req.headers.authorization?.replace('Bearer ', '');
  
  if (!token) {
    return res.status(401).json({ message: 'Unauthorized' });
  }
  
  const order = orders.find(o => o.id === id);
  
  if (!order) {
    return res.status(404).json({ message: 'Order not found' });
  }
  
  res.json({
    data: order,
    message: 'success'
  });
});

app.post('/api/v1/orders/:id/cancel', (req, res) => {
  const id = parseInt(req.params.id);
  const token = req.headers.authorization?.replace('Bearer ', '');
  
  if (!token) {
    return res.status(401).json({ message: 'Unauthorized' });
  }
  
  const order = orders.find(o => o.id === id);
  
  if (!order) {
    return res.status(404).json({ message: 'Order not found' });
  }
  
  if (order.status !== 'pending') {
    return res.status(400).json({ message: 'Order tidak dapat dibatalkan' });
  }
  
  // Restore stock
  for (const item of order.items) {
    for (const e of events) {
      const ticket = e.ticket_types.find(t => t.id === item.ticket_type_id);
      if (ticket) {
        ticket.remaining_quantity += item.quantity;
        ticket.sold_quantity -= item.quantity;
        break;
      }
    }
  }
  
  order.status = 'cancelled';
  order.cancelled_at = new Date().toISOString();
  
  res.json({
    data: order,
    message: 'success'
  });
});

app.post('/api/v1/orders/:id/pay', (req, res) => {
  const id = parseInt(req.params.id);
  const { payment_method } = req.body;
  const token = req.headers.authorization?.replace('Bearer ', '');
  
  if (!token) {
    return res.status(401).json({ message: 'Unauthorized' });
  }
  
  const order = orders.find(o => o.id === id);
  
  if (!order) {
    return res.status(404).json({ message: 'Order not found' });
  }
  
  if (order.status !== 'pending') {
    return res.status(400).json({ message: 'Order tidak dapat dibayar' });
  }
  
  if (!payment_method) {
    return res.status(422).json({
      message: 'validation failed',
      errors: {
        payment_method: ['Metode pembayaran wajib dipilih']
      }
    });
  }
  
  order.status = 'paid';
  order.paid_at = new Date().toISOString();
  
  res.json({
    data: {
      order_id: order.id,
      order_code: order.order_code,
      payment_status: 'success',
      order_status: 'paid',
      payment_method: payment_method,
      payment_code: `PAY-${new Date().toISOString().slice(0,10).replace(/-/g,'')}-${String(order.id).padStart(6, '0')}`,
      amount: order.total_amount,
      paid_at: order.paid_at,
      generated_ticket_count: order.items.reduce((sum, item) => sum + item.quantity, 0)
    },
    message: 'success'
  });
});

// ============ TICKETS ============
app.get('/api/v1/tickets', (req, res) => {
  const token = req.headers.authorization?.replace('Bearer ', '');
  
  if (!token) {
    return res.status(401).json({ message: 'Unauthorized' });
  }
  
  const tickets = [];
  for (const order of orders) {
    if (order.status === 'paid') {
      for (const item of order.items) {
        for (let i = 0; i < item.quantity; i++) {
          tickets.push({
            id: ticketId++,
            ticket_code: `TIX-${new Date().toISOString().slice(0,10).replace(/-/g,'')}-${String(ticketId).padStart(6, '0')}`,
            status: 'active',
            event: {
              id: 1,
              title: item.event_title,
              venue_name: 'Gelora Bung Karno',
              city: 'Jakarta',
              event_at: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString()
            }
          });
        }
      }
    }
  }
  
  res.json({
    data: tickets,
    message: 'success'
  });
});

app.get('/api/v1/tickets/:id', (req, res) => {
  const id = parseInt(req.params.id);
  const token = req.headers.authorization?.replace('Bearer ', '');
  
  if (!token) {
    return res.status(401).json({ message: 'Unauthorized' });
  }
  
  const ticket = {
    id: id,
    ticket_code: `TIX-${new Date().toISOString().slice(0,10).replace(/-/g,'')}-${String(id).padStart(6, '0')}`,
    qr_code_value: `TIX-${new Date().toISOString().slice(0,10).replace(/-/g,'')}-${String(id).padStart(6, '0')}-${Math.random().toString(36).substring(2, 10)}`,
    status: 'active',
    holder: {
      name: users.length > 0 ? users[0].name : 'User',
      email: users.length > 0 ? users[0].email : 'user@example.com'
    },
    event: {
      id: 1,
      title: 'Konser Ambyar Festival',
      venue_name: 'Gelora Bung Karno',
      venue_address: 'Jl. Stadion No. 1',
      city: 'Jakarta',
      event_at: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString()
    },
    ticket_type: {
      id: 1,
      name: 'VIP',
      price: 500000
    }
  };
  
  res.json({
    data: ticket,
    message: 'success'
  });
});

// ============ START SERVER ============
app.listen(port, () => {
  console.log('═══════════════════════════════════════════════');
  console.log('✅ BACKEND BERHASIL DIJALANKAN!');
  console.log(`📡 Server running on http://localhost:${port}`);
  console.log(`🏥 Health check: http://localhost:${port}/health`);
  console.log('═══════════════════════════════════════════════');
  console.log('📋 Available endpoints:');
  console.log('  POST /api/v1/auth/register  - Register');
  console.log('  POST /api/v1/auth/login     - Login');
  console.log('  POST /api/v1/auth/logout    - Logout');
  console.log('  GET  /api/v1/me             - Profile');
  console.log('  PATCH /api/v1/me            - Update Profile');
  console.log('  GET  /api/v1/categories     - Categories');
  console.log('  GET  /api/v1/events         - Events List');
  console.log('  GET  /api/v1/events/:id     - Event Detail');
  console.log('  POST /api/v1/orders         - Create Order');
  console.log('  GET  /api/v1/orders         - Orders List');
  console.log('  GET  /api/v1/orders/:id     - Order Detail');
  console.log('  POST /api/v1/orders/:id/cancel - Cancel Order');
  console.log('  POST /api/v1/orders/:id/pay - Pay Order');
  console.log('  GET  /api/v1/tickets        - Tickets List');
  console.log('  GET  /api/v1/tickets/:id    - Ticket Detail');
  console.log('═══════════════════════════════════════════════');
  console.log('💡 Press CTRL+C to stop the server');
});