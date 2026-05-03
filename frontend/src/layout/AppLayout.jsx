import { Layout, Menu, Typography } from 'antd'
import { Link, Outlet, useLocation } from 'react-router-dom'

const { Header, Sider, Content } = Layout

const menuItems = [
  { key: 'employees', label: <Link to="/employees">Employees</Link> },
  { key: 'insights', label: <Link to="/insights">Insights</Link> },
]

export default function AppLayout() {
  const location = useLocation()
  const selectedKey = location.pathname.startsWith('/employees')
    ? 'employees'
    : 'insights'

  return (
    <Layout style={{ minHeight: '100vh' }}>
      <Sider breakpoint="lg" collapsedWidth={0}>
        <div style={{ padding: '16px 12px' }}>
          <Typography.Title level={5} style={{ color: '#fff', margin: 0 }}>
            Salary Management
          </Typography.Title>
        </div>
        <Menu theme="dark" mode="inline" selectedKeys={[selectedKey]} items={menuItems} />
      </Sider>
      <Layout>
        <Header
          style={{
            background: '#fff',
            padding: '0 24px',
            borderBottom: '1px solid #f0f0f0',
            display: 'flex',
            alignItems: 'center',
          }}
        >
          <Typography.Text type="secondary">HR workspace</Typography.Text>
        </Header>
        <Content style={{ padding: 24, background: '#f5f5f5' }}>
          <Outlet />
        </Content>
      </Layout>
    </Layout>
  )
}
