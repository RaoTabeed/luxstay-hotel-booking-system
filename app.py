

from flask import Flask, render_template, request, jsonify, redirect, url_for, flash, session
import oracledb
from datetime import datetime, date
from decimal import Decimal
from functools import wraps
import os
import re

# Load local environment variables from .env (if present, without overriding OS env vars)
script_dir = os.path.dirname(os.path.abspath(__file__))

def _load_env_file(env_path):
    if not os.path.isfile(env_path):
        return
    with open(env_path, encoding='utf-8') as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith('#') or '=' not in line:
                continue
            key, value = line.split('=', 1)
            key = key.strip()
            value = value.strip().strip('"').strip("'")
            if key:
                os.environ.setdefault(key, value)

_load_env_file(os.path.join(script_dir, ".env"))

# Initialize Oracle thick mode for Oracle 11g XE compatibility (if client exists)
client_path = os.environ.get(
    "ORACLE_CLIENT_DIR",
    os.path.join(script_dir, "oracle_client", "instantclient_21_15")
)
if os.path.isdir(client_path):
    oracledb.init_oracle_client(lib_dir=client_path)

app = Flask(__name__)
app.secret_key = os.environ.get('FLASK_SECRET_KEY') or os.urandom(32)

# ─────────────────────────────────────────────
# Oracle DB Connection
# ─────────────────────────────────────────────
DB_CONFIG = {
    "user":     os.environ.get("DB_USER", "system"),
    "password": os.environ.get("DB_PASSWORD", ""),
    "dsn":      os.environ.get("DB_DSN", "localhost:1521/XE"),
    "schema":   os.environ.get("DB_SCHEMA", "RMT")
}

def get_db():
    """Create and return an Oracle DB connection."""
    if not DB_CONFIG["password"]:
        print("[DB ERROR] DB_PASSWORD is not set. Configure it in your .env file or environment variables.")
        return None
    try:
        conn = oracledb.connect(
            user=DB_CONFIG["user"],
            password=DB_CONFIG["password"],
            dsn=DB_CONFIG["dsn"]
        )
        # Set workspace schema where project tables live
        schema = DB_CONFIG["schema"].strip()
        if schema and re.match(r'^[A-Za-z0-9_]+$', schema):
            cur = conn.cursor()
            cur.execute(f"ALTER SESSION SET CURRENT_SCHEMA = {schema}")
            cur.close()
        return conn
    except oracledb.DatabaseError as e:
        print(f"[DB ERROR] {e}")
        return None

VALID_PAYMENT_METHODS = ('CASH', 'CREDIT_CARD', 'DEBIT_CARD', 'BANK_TRANSFER')

def parse_int(value, default=None, min_value=None, max_value=None):
    """Safely parse an integer from query/form input."""
    if value is None:
        return default
    text = str(value).strip()
    if text == '':
        return default
    try:
        num = int(text)
    except ValueError:
        return default
    if min_value is not None and num < min_value:
        return default
    if max_value is not None and num > max_value:
        return default
    return num

def serialize_value(val):
    """Convert Oracle/Python types to JSON-safe primitives preserving ints."""
    if hasattr(val, 'isoformat'):
        return val.isoformat()
    if isinstance(val, Decimal):
        return int(val) if val == val.to_integral_value() else float(val)
    if isinstance(val, (int, float)) and not isinstance(val, bool):
        return val
    return val

def get_table_columns(table_name):
    """Return uppercase column names for a table in the RMT schema."""
    rows = query_db(
        "SELECT column_name FROM all_tab_columns WHERE owner = 'RMT' AND table_name = :t",
        {'t': table_name.upper()}
    )
    return {r['column_name'].upper() for r in rows}

def query_db(sql, params=None, fetchone=False):
    """Execute a SELECT query and return results as list of dicts."""
    conn = get_db()
    if not conn:
        return [] if not fetchone else None
    try:
        cur = conn.cursor()
        cur.execute(sql, params or {})
        if not cur.description:
            return None if fetchone else []
        columns = [col[0].lower() for col in cur.description]
        rows = cur.fetchall()
        result = [dict(zip(columns, row)) for row in rows]
        return result[0] if fetchone and result else (None if fetchone else result)
    except oracledb.DatabaseError as e:
        print(f"[QUERY ERROR] {e}")
        return None if fetchone else []
    finally:
        conn.close()

def execute_db(sql, params=None):
    """Execute INSERT/UPDATE/DELETE and commit."""
    conn = get_db()
    if not conn:
        return False, "Database connection failed"
    try:
        cur = conn.cursor()
        cur.execute(sql, params or {})
        conn.commit()
        return True, "Success"
    except oracledb.DatabaseError as e:
        conn.rollback()
        error_msg = str(e)
        print(f"[EXECUTE ERROR] {error_msg}")
        return False, error_msg
    finally:
        conn.close()

# ─────────────────────────────────────────────
# Auth decorators
# ─────────────────────────────────────────────
def login_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        if 'guest_id' not in session:
            flash('Please log in to continue.', 'warning')
            return redirect(url_for('login'))
        return f(*args, **kwargs)
    return decorated

# ─────────────────────────────────────────────
# Routes — Public
# ─────────────────────────────────────────────
@app.route('/')
def index():
    hotels = query_db("SELECT * FROM hotel ORDER BY hotel_name")
    room_types = query_db("SELECT * FROM room_type ORDER BY base_price")
    stats = query_db("""
        SELECT
            (SELECT COUNT(*) FROM hotel)   AS total_hotels,
            (SELECT COUNT(*) FROM room WHERE status = 'AVAILABLE') AS available_rooms,
            (SELECT COUNT(*) FROM guest)   AS total_guests,
            (SELECT COUNT(*) FROM booking) AS total_bookings
        FROM dual
    """, fetchone=True)
    return render_template('index.html', hotels=hotels, room_types=room_types, stats=stats)

@app.route('/rooms')
def rooms():
    raw_hotel_id = request.args.get('hotel_id', '').strip()
    room_type = request.args.get('room_type', '').strip()
    raw_min_price = request.args.get('min_price', '').strip()
    raw_max_price = request.args.get('max_price', '').strip()

    min_price = parse_int(raw_min_price, default=0, min_value=0)
    max_price = parse_int(raw_max_price, default=99999, min_value=0)
    hotel_id = parse_int(raw_hotel_id, default=None, min_value=1)

    if raw_min_price and parse_int(raw_min_price, default=None, min_value=0) is None:
        flash('Invalid minimum price — showing results from PKR 0.', 'warning')
    if raw_max_price and parse_int(raw_max_price, default=None, min_value=0) is None:
        flash('Invalid maximum price — showing results with no upper limit.', 'warning')
    if raw_hotel_id and hotel_id is None:
        flash('Invalid hotel filter ignored.', 'warning')
    if min_price > max_price:
        flash('Minimum price cannot exceed maximum price — swapped automatically.', 'info')
        min_price, max_price = max_price, min_price

    sql = """
        SELECT r.room_id, r.room_number, r.floor_no, r.status,
               rt.type_name, rt.base_price, rt.max_occupancy,
               h.hotel_name, h.city,
               (SELECT COUNT(*) FROM room_amenity ra WHERE ra.room_id = r.room_id) AS amenity_count
        FROM room r
        JOIN room_type rt ON r.room_type_id = rt.room_type_id
        JOIN hotel h ON r.hotel_id = h.hotel_id
        WHERE rt.base_price BETWEEN :min_p AND :max_p
    """
    params = {'min_p': min_price, 'max_p': max_price}

    if hotel_id is not None:
        sql += " AND r.hotel_id = :hid"
        params['hid'] = hotel_id
    if room_type:
        sql += " AND rt.type_name = :rtype"
        params['rtype'] = room_type

    sql += " ORDER BY rt.base_price, r.room_number"

    room_list = query_db(sql, params)
    hotels = query_db("SELECT * FROM hotel ORDER BY hotel_name")
    room_types = query_db("SELECT DISTINCT type_name FROM room_type ORDER BY type_name")
    filters = {
        'hotel_id': str(hotel_id) if hotel_id is not None else '',
        'room_type': room_type,
        'min_price': '' if not raw_min_price else str(min_price),
        'max_price': '' if not raw_max_price else str(max_price),
    }
    return render_template('rooms.html', rooms=room_list, hotels=hotels,
                           room_types=room_types, filters=filters)

@app.route('/room/<int:room_id>')
def room_detail(room_id):
    room = query_db("""
        SELECT r.room_id, r.room_number, r.floor_no, r.status,
               rt.type_name, rt.base_price, rt.max_occupancy,
               h.hotel_name, h.city, h.phone, h.email, h.address
        FROM room r
        JOIN room_type rt ON r.room_type_id = rt.room_type_id
        JOIN hotel h ON r.hotel_id = h.hotel_id
        WHERE r.room_id = :rid
    """, {'rid': room_id}, fetchone=True)

    if not room:
        flash('Room not found.', 'danger')
        return redirect(url_for('rooms'))

    amenities = query_db("""
        SELECT a.amenity_name, a.description
        FROM amenity a
        JOIN room_amenity ra ON a.amenity_id = ra.amenity_id
        WHERE ra.room_id = :rid
    """, {'rid': room_id})

    discounts = query_db("""
        SELECT discount_code, discount_pct, valid_from, valid_to
        FROM discount
        WHERE valid_to >= TRUNC(SYSDATE)
          AND valid_from <= TRUNC(SYSDATE)
        ORDER BY discount_pct DESC
    """)

    return render_template('room_detail.html', room=room, amenities=amenities, discounts=discounts)

# ─────────────────────────────────────────────
# Routes — Auth
# ─────────────────────────────────────────────
@app.route('/login', methods=['GET', 'POST'])
def login():
    if request.method == 'POST':
        email = request.form.get('email', '').strip()
        cnic = request.form.get('cnic', '').strip()
        if not email or not cnic:
            flash('Please enter both email and CNIC.', 'warning')
            return render_template('login.html')
        guest = query_db(
            "SELECT * FROM guest WHERE LOWER(email) = LOWER(:email) AND cnic = :cnic",
            {'email': email, 'cnic': cnic}, fetchone=True
        )
        if guest:
            session['guest_id'] = guest['guest_id']
            session['guest_name'] = f"{guest['first_name']} {guest['last_name']}".strip()
            flash(f"Welcome back, {guest['first_name']}!", 'success')
            return redirect(url_for('dashboard'))
        else:
            flash('Invalid email or CNIC. Please try again.', 'danger')
    return render_template('login.html')

@app.route('/register', methods=['GET', 'POST'])
def register():
    if request.method == 'POST':
        data = {
            'fname': request.form.get('first_name', '').strip(),
            'lname': request.form.get('last_name', '').strip(),
            'email': request.form.get('email', '').strip(),
            'phone': request.form.get('phone', '').strip(),
            'cnic':  request.form.get('cnic', '').strip(),
            'city':  request.form.get('city', '').strip() or None
        }
        if not all([data['fname'], data['lname'], data['email'], data['phone'], data['cnic']]):
            flash('Please fill in all required fields.', 'danger')
            return render_template('register.html', form=data)
        if not re.match(r'^[^@\s]+@[^@\s]+\.[^@\s]+$', data['email']):
            flash('Please enter a valid email address.', 'danger')
            return render_template('register.html', form=data)
        if len(data['phone']) < 10:
            flash('Phone number must be at least 10 characters long.', 'danger')
            return render_template('register.html', form=data)
        if len(data['cnic']) != 15:
            flash('CNIC must be exactly 15 characters (e.g. 35202-1234567-1).', 'danger')
            return render_template('register.html', form=data)

        existing = query_db(
            "SELECT guest_id FROM guest WHERE LOWER(email) = LOWER(:e)",
            {'e': data['email']}, fetchone=True
        )
        if existing:
            flash('This email is already registered.', 'danger')
            return render_template('register.html', form=data)

        existing_cnic = query_db(
            "SELECT guest_id FROM guest WHERE cnic = :c",
            {'c': data['cnic']}, fetchone=True
        )
        if existing_cnic:
            flash('This CNIC is already registered.', 'danger')
            return render_template('register.html', form=data)

        ok, msg = execute_db("""
            INSERT INTO guest VALUES (
                seq_guest.NEXTVAL, :fname, :lname, :email, :phone, :cnic, :city
            )
        """, data)
        if ok:
            flash('Registration successful! Please log in.', 'success')
            return redirect(url_for('login'))
        else:
            flash(f'Registration failed: {msg}', 'danger')
            return render_template('register.html', form=data)
    return render_template('register.html', form={})

@app.route('/logout')
def logout():
    session.clear()
    flash('You have been logged out.', 'info')
    return redirect(url_for('index'))

# ─────────────────────────────────────────────
# Routes — Guest Dashboard & Bookings
# ─────────────────────────────────────────────
@app.route('/dashboard')
@login_required
def dashboard():
    guest_id = session['guest_id']
    bookings = query_db("""
        SELECT b.booking_id, b.check_in, b.check_out,
               (b.check_out - b.check_in) AS nights,
               b.total_amount, b.status, b.booked_on,
               r.room_number, rt.type_name, h.hotel_name,
               NVL(d.discount_code, 'None') AS discount_code
        FROM booking b
        JOIN room r ON b.room_id = r.room_id
        JOIN room_type rt ON r.room_type_id = rt.room_type_id
        JOIN hotel h ON r.hotel_id = h.hotel_id
        LEFT JOIN discount d ON b.discount_id = d.discount_id
        WHERE b.guest_id = :gid
        ORDER BY b.check_in DESC
    """, {'gid': guest_id})

    spend = query_db("""
        SELECT NVL(SUM(CASE WHEN status != 'CANCELLED' THEN total_amount ELSE 0 END), 0) AS total_spend,
               COUNT(*) AS booking_count
        FROM booking WHERE guest_id = :gid
    """, {'gid': guest_id}, fetchone=True)

    return render_template('dashboard.html', bookings=bookings, spend=spend)

@app.route('/book/<int:room_id>', methods=['GET', 'POST'])
@login_required
def book_room(room_id):
    guest_id = session['guest_id']

    room = query_db("""
        SELECT r.room_id, r.room_number, r.floor_no, r.status,
               rt.type_name, rt.base_price, rt.max_occupancy,
               h.hotel_name, h.city
        FROM room r
        JOIN room_type rt ON r.room_type_id = rt.room_type_id
        JOIN hotel h ON r.hotel_id = h.hotel_id
        WHERE r.room_id = :rid AND r.status = 'AVAILABLE'
    """, {'rid': room_id}, fetchone=True)

    if not room:
        flash('This room is not available for booking.', 'danger')
        return redirect(url_for('rooms'))

    discounts = query_db("""
        SELECT discount_id, discount_code, discount_pct
        FROM discount
        WHERE valid_to >= TRUNC(SYSDATE)
          AND valid_from <= TRUNC(SYSDATE)
        ORDER BY discount_pct DESC
    """)

    if request.method == 'POST':
        check_in  = (request.form.get('check_in') or '').strip()
        check_out = (request.form.get('check_out') or '').strip()
        raw_disc_id = (request.form.get('discount_id') or '').strip()
        payment_method = (request.form.get('payment_method') or 'CASH').strip().upper()
        form_data = {
            'check_in': check_in,
            'check_out': check_out,
            'discount_id': raw_disc_id,
            'payment_method': payment_method,
        }

        if not check_in or not check_out:
            flash('Please select both check-in and check-out dates.', 'danger')
            return render_template('book.html', room=room, discounts=discounts, form=form_data)

        try:
            ci = datetime.strptime(check_in, '%Y-%m-%d').date()
            co = datetime.strptime(check_out, '%Y-%m-%d').date()
            if ci < date.today():
                raise ValueError("Check-in date cannot be in the past.")
            nights = (co - ci).days
            if nights <= 0:
                raise ValueError("Check-out must be after check-in.")
        except ValueError as e:
            msg = str(e) if 'Check-' in str(e) else 'Please enter valid dates (YYYY-MM-DD).'
            flash(msg, 'danger')
            return render_template('book.html', room=room, discounts=discounts, form=form_data)

        if payment_method not in VALID_PAYMENT_METHODS:
            flash('Invalid payment method selected.', 'danger')
            return render_template('book.html', room=room, discounts=discounts, form=form_data)

        disc_id = None
        discount_pct = 0.0
        if raw_disc_id:
            disc_id = parse_int(raw_disc_id, default=None, min_value=1)
            if disc_id is None:
                flash('Invalid discount selection.', 'danger')
                return render_template('book.html', room=room, discounts=discounts, form=form_data)
            disc = query_db("""
                SELECT discount_pct FROM discount
                WHERE discount_id = :did
                  AND valid_to >= TRUNC(SYSDATE)
                  AND valid_from <= TRUNC(SYSDATE)
            """, {'did': disc_id}, fetchone=True)
            if not disc:
                flash('Selected discount code is invalid or expired.', 'danger')
                return render_template('book.html', room=room, discounts=discounts, form=form_data)
            discount_pct = float(disc['discount_pct'])

        overlap = query_db("""
            SELECT booking_id FROM booking
            WHERE room_id = :rid
              AND status IN ('PENDING', 'CONFIRMED', 'CHECKED_IN')
              AND check_in < TO_DATE(:co, 'YYYY-MM-DD')
              AND check_out > TO_DATE(:ci, 'YYYY-MM-DD')
              AND ROWNUM = 1
        """, {'rid': room_id, 'ci': check_in, 'co': check_out}, fetchone=True)
        if overlap:
            flash('This room is already reserved for overlapping dates. Please choose different dates.', 'warning')
            return render_template('book.html', room=room, discounts=discounts, form=form_data)

        base_amount = float(room['base_price']) * nights
        total_amount = round(base_amount * (1 - discount_pct / 100.0), 2)

        # Insert booking and payment atomically in a single transaction.
        # Use TRUNC(SYSDATE) so same-day check-in satisfies CHK_BOOKED_ON (booked_on <= check_in).
        conn = get_db()
        if not conn:
            flash('Database connection failed. Please try again.', 'danger')
            return render_template('book.html', room=room, discounts=discounts, form=form_data)
        try:
            cur = conn.cursor()
            out_bid = cur.var(oracledb.NUMBER)
            cur.execute("""
                INSERT INTO booking VALUES (
                    seq_booking.NEXTVAL, :gid, :rid, :did,
                    TO_DATE(:ci, 'YYYY-MM-DD'), TO_DATE(:co, 'YYYY-MM-DD'),
                    :amt, 'CONFIRMED', TRUNC(SYSDATE)
                )
                RETURNING booking_id INTO :out_bid
            """, {
                'gid': guest_id, 'rid': room_id, 'did': disc_id,
                'ci': check_in, 'co': check_out, 'amt': total_amount,
                'out_bid': out_bid
            })
            booking_id = int(out_bid.getvalue()[0])

            if total_amount > 0:
                cur.execute("""
                    INSERT INTO payment VALUES (
                        seq_payment.NEXTVAL, :bid, :amt, TRUNC(SYSDATE), :method
                    )
                """, {
                    'bid': booking_id,
                    'amt': total_amount,
                    'method': payment_method
                })

            conn.commit()
            flash(f'Booking #{booking_id} confirmed! Total: PKR {total_amount:,.0f}', 'success')
            return redirect(url_for('dashboard'))
        except oracledb.DatabaseError as e:
            conn.rollback()
            print(f"[BOOKING ERROR] {e}")
            flash(f'Booking failed: {e}', 'danger')
            return render_template('book.html', room=room, discounts=discounts, form=form_data)
        finally:
            conn.close()

    return render_template('book.html', room=room, discounts=discounts, form={})

@app.route('/cancel/<int:booking_id>', methods=['POST'])
@login_required
def cancel_booking(booking_id):
    """Cancel a booking — only if it's CONFIRMED or PENDING."""
    guest_id = session['guest_id']
    booking = query_db("""
        SELECT booking_id, status, room_id FROM booking
        WHERE booking_id = :bid AND guest_id = :gid
    """, {'bid': booking_id, 'gid': guest_id}, fetchone=True)

    if not booking:
        flash('Booking not found.', 'danger')
        return redirect(url_for('dashboard'))

    if booking['status'] not in ('CONFIRMED', 'PENDING'):
        flash('Only confirmed or pending bookings can be cancelled.', 'warning')
        return redirect(url_for('dashboard'))

    ok, msg = execute_db("""
        UPDATE booking SET status = 'CANCELLED' WHERE booking_id = :bid
    """, {'bid': booking_id})

    if ok:
        flash('Booking cancelled successfully.', 'success')
    else:
        flash(f'Cancellation failed: {msg}', 'danger')

    return redirect(url_for('dashboard'))

# ─────────────────────────────────────────────
# Routes — Admin / Reports (Manager view)
# ─────────────────────────────────────────────
@app.route('/admin')
def admin():
    revenue = query_db("""
        SELECT h.hotel_name,
               COUNT(CASE WHEN b.status != 'CANCELLED' THEN b.booking_id END) AS total_bookings,
               NVL(SUM(CASE WHEN b.status != 'CANCELLED' THEN b.total_amount ELSE 0 END), 0) AS total_revenue
        FROM hotel h
        LEFT JOIN room r ON h.hotel_id = r.hotel_id
        LEFT JOIN booking b ON r.room_id = b.room_id
        GROUP BY h.hotel_name
        ORDER BY total_revenue DESC
    """)

    # Oracle 11g compatible: use ROWNUM instead of FETCH FIRST
    recent = query_db("""
        SELECT * FROM (
            SELECT b.booking_id,
                   g.first_name || ' ' || g.last_name AS guest_name,
                   r.room_number, rt.type_name, h.hotel_name,
                   b.check_in, b.check_out, b.total_amount, b.status
            FROM booking b
            JOIN guest g ON b.guest_id = g.guest_id
            JOIN room r ON b.room_id = r.room_id
            JOIN room_type rt ON r.room_type_id = rt.room_type_id
            JOIN hotel h ON r.hotel_id = h.hotel_id
            ORDER BY b.booking_id DESC
        ) WHERE ROWNUM <= 20
    """)

    payments = query_db("""
        SELECT payment_method,
               COUNT(*) AS tx_count,
               SUM(amount_paid) AS total
        FROM payment
        GROUP BY payment_method
        ORDER BY total DESC
    """)

    popular = query_db("""
        SELECT rt.type_name, COUNT(b.booking_id) AS total_bookings
        FROM booking b
        JOIN room r ON b.room_id = r.room_id
        JOIN room_type rt ON r.room_type_id = rt.room_type_id
        WHERE b.status != 'CANCELLED'
        GROUP BY rt.type_name
        HAVING COUNT(b.booking_id) > 3
        ORDER BY total_bookings DESC
    """)

    top_guests = query_db("""
        SELECT * FROM (
            SELECT g.first_name || ' ' || g.last_name AS guest_name,
                   g.email,
                   COUNT(CASE WHEN b.status != 'CANCELLED' THEN b.booking_id END) AS bookings,
                   NVL(SUM(CASE WHEN b.status != 'CANCELLED' THEN b.total_amount ELSE 0 END), 0) AS total_spend
            FROM guest g
            LEFT JOIN booking b ON g.guest_id = b.guest_id
            GROUP BY g.guest_id, g.first_name, g.last_name, g.email
            ORDER BY total_spend DESC
        ) WHERE ROWNUM <= 10
    """)

    # Room status summary
    room_status = query_db("""
        SELECT status, COUNT(*) AS cnt
        FROM room
        GROUP BY status
        ORDER BY status
    """)

    return render_template('admin.html',
                           revenue=revenue, recent=recent,
                           payments=payments, popular=popular,
                           top_guests=top_guests, room_status=room_status)

# ─────────────────────────────────────────────
# Routes — Staff Management
# ─────────────────────────────────────────────
@app.route('/staff')
def staff():
    """View all staff with their specialization details."""
    staff_cols = get_table_columns('STAFF')

    if {'HOTEL_ID', 'STAFF_TYPE', 'FIRST_NAME', 'SALARY'}.issubset(staff_cols):
        staff_mode = 'hotel'
        all_staff = query_db("""
            SELECT s.staff_id, s.first_name, s.last_name, s.phone, s.email,
                   s.hire_date, s.salary, s.staff_type, h.hotel_name,
                   r.desk_number, r.shift,
                   hk.assigned_floor, hk.duty_schedule
            FROM staff s
            JOIN hotel h ON s.hotel_id = h.hotel_id
            LEFT JOIN receptionist r ON s.staff_id = r.staff_id
            LEFT JOIN housekeeping hk ON s.staff_id = hk.staff_id
            ORDER BY h.hotel_name, s.staff_type, s.last_name
        """)

        staff_stats = query_db("""
            SELECT
                COUNT(*) AS total_staff,
                SUM(CASE WHEN staff_type = 'RECEPTIONIST' THEN 1 ELSE 0 END) AS receptionists,
                SUM(CASE WHEN staff_type = 'HOUSEKEEPING' THEN 1 ELSE 0 END) AS housekeepers,
                ROUND(AVG(salary), 0) AS avg_salary
            FROM staff
        """, fetchone=True)
    else:
        # Compatibility with the existing RMT.STAFF table structure (NAME, DOB, PHONE, ADDRESS, ROLE, DEPT_ID)
        staff_mode = 'legacy'
        all_staff = query_db("""
            SELECT s.staff_id, s.name, s.dob, s.phone, s.address, s.role,
                   NVL(d.dept_name, 'General') AS dept_name,
                   CASE
                       WHEN r.staff_id IS NOT NULL THEN 'RECEPTIONIST'
                       WHEN hk.staff_id IS NOT NULL THEN 'HOUSEKEEPING'
                       ELSE UPPER(NVL(s.role, 'STAFF'))
                   END AS staff_type,
                   r.desk_number, r.shift,
                   hk.assigned_floor, hk.duty_schedule
            FROM staff s
            LEFT JOIN departments d ON s.dept_id = d.dept_id
            LEFT JOIN receptionist r ON s.staff_id = r.staff_id
            LEFT JOIN housekeeping hk ON s.staff_id = hk.staff_id
            ORDER BY s.staff_id
        """)

        staff_stats = query_db("""
            SELECT
                (SELECT COUNT(*) FROM staff) AS total_staff,
                (SELECT COUNT(*) FROM receptionist) AS receptionists,
                (SELECT COUNT(*) FROM housekeeping) AS housekeepers,
                (SELECT COUNT(DISTINCT dept_id) FROM staff) AS dept_count
            FROM dual
        """, fetchone=True)

    return render_template('staff.html', staff=all_staff, staff_stats=staff_stats, staff_mode=staff_mode)

# ─────────────────────────────────────────────
# API — JSON endpoints for AJAX
# ─────────────────────────────────────────────
@app.route('/api/rooms')
def api_rooms():
    rooms = query_db("""
        SELECT r.room_id, r.room_number, r.status,
               rt.type_name, rt.base_price, h.hotel_name, h.city
        FROM room r
        JOIN room_type rt ON r.room_type_id = rt.room_type_id
        JOIN hotel h ON r.hotel_id = h.hotel_id
        WHERE r.status = 'AVAILABLE'
        ORDER BY rt.base_price
    """)
    for r in rooms:
        for k, v in r.items():
            r[k] = serialize_value(v)
    return jsonify(rooms)

@app.route('/api/stats')
def api_stats():
    stats = query_db("""
        SELECT
            (SELECT COUNT(*) FROM hotel) AS hotels,
            (SELECT COUNT(*) FROM room WHERE status = 'AVAILABLE') AS available,
            (SELECT COUNT(*) FROM guest) AS guests,
            (SELECT COUNT(*) FROM booking WHERE status IN ('CONFIRMED','CHECKED_IN')) AS active_bookings,
            (SELECT NVL(SUM(total_amount),0) FROM booking WHERE status = 'COMPLETED') AS total_revenue
        FROM dual
    """, fetchone=True)
    if stats:
        for k, v in stats.items():
            stats[k] = serialize_value(v)
    return jsonify(stats or {})

# ─────────────────────────────────────────────
# Error Handlers
# ─────────────────────────────────────────────
@app.errorhandler(404)
def not_found(e):
    return render_template('error.html', code=404, title='Page Not Found',
                           message='The page you are looking for does not exist or may have been moved.'), 404

@app.errorhandler(500)
def server_error(e):
    return render_template('error.html', code=500, title='Server Error',
                           message='Something went wrong on our side. Please try again shortly.'), 500

# ─────────────────────────────────────────────
# Entry point
# ─────────────────────────────────────────────
if __name__ == '__main__':
    debug_mode = os.environ.get('FLASK_DEBUG', 'false').lower() in ('1', 'true', 'yes')
    port = parse_int(os.environ.get('PORT', '5000'), default=5000, min_value=1, max_value=65535)
    app.run(debug=debug_mode, port=port)